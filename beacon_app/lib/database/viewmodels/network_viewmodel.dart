import 'package:flutter/foundation.dart';
import '../models/device_model.dart';
import '../models/activity_log_model.dart';
import '../repositories/device_repository.dart';
import '../repositories/activity_log_repository.dart';

class NetworkViewModel extends ChangeNotifier {
  final DeviceRepository _deviceRepository = DeviceRepository();
  final ActivityLogRepository _activityRepository = ActivityLogRepository();
  
  List<DeviceModel> _connectedDevices = [];
  List<ActivityLogModel> _networkLogs = [];
  bool _isLoading = false;
  String? _error;

  List<DeviceModel> get connectedDevices => _connectedDevices;
  List<ActivityLogModel> get networkLogs => _networkLogs;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  List<DeviceModel> get activeConnections => 
      _connectedDevices.where((d) => d.status == 'online').toList();
  
  int get activeCount => activeConnections.length;
  int get totalDevices => _connectedDevices.length;

  Future<void> loadConnectedDevices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _connectedDevices = await _deviceRepository.getAllDevices();
      debugPrint('[NetworkVM] Loaded ${_connectedDevices.length} devices');
    } catch (e) {
      _error = 'Failed to load devices: $e';
      debugPrint('[NetworkVM] Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadNetworkLogs() async {
    _isLoading = true;
    notifyListeners();

    try {
      final allLogs = await _activityRepository.getAllActivityLogs();
      _networkLogs = allLogs
          .where((log) => 
              log.eventType == 'connection' || 
              log.eventType == 'disconnection' ||
              log.eventType == 'network')
          .toList();
      debugPrint('[NetworkVM] Loaded ${_networkLogs.length} network logs');
    } catch (e) {
      _error = 'Failed to load network logs: $e';
      debugPrint('[NetworkVM] Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logConnection(String deviceId, String deviceName) async {
    try {
      final device = DeviceModel(
        deviceId: deviceId,
        deviceName: deviceName,
        lastSeen: DateTime.now().toIso8601String(),
        signalStrength: 0,
        status: 'online',
      );
      
      await _deviceRepository.saveDevice(device);
      
      await _activityRepository.addActivityLog(ActivityLogModel(
        eventType: 'connection',
        description: 'Device connected: $deviceName ($deviceId)',
        timestamp: DateTime.now().toIso8601String(),
      ));
      
      await loadConnectedDevices();
      await loadNetworkLogs();
      debugPrint('[NetworkVM] Connection logged: $deviceId');
    } catch (e) {
      _error = 'Failed to log connection: $e';
      debugPrint('[NetworkVM] Error: $e');
      notifyListeners();
    }
  }

  Future<void> logDisconnection(String deviceId) async {
    try {
      await _deviceRepository.updateDeviceStatus(deviceId, 'offline');
      
      final device = _connectedDevices.firstWhere(
        (d) => d.deviceId == deviceId,
        orElse: () => DeviceModel(
          deviceId: deviceId,
          deviceName: 'Unknown',
          lastSeen: DateTime.now().toIso8601String(),
          signalStrength: 0,
          status: 'offline',
        ),
      );
      
      await _activityRepository.addActivityLog(ActivityLogModel(
        eventType: 'disconnection',
        description: 'Device disconnected: ${device.deviceName} ($deviceId)',
        timestamp: DateTime.now().toIso8601String(),
      ));
      
      await loadConnectedDevices();
      await loadNetworkLogs();
      debugPrint('[NetworkVM] Disconnection logged: $deviceId');
    } catch (e) {
      _error = 'Failed to log disconnection: $e';
      debugPrint('[NetworkVM] Error: $e');
      notifyListeners();
    }
  }

  Future<void> updateDeviceLastSeen(String deviceId) async {
    try {
      final timestamp = DateTime.now().toIso8601String();
      await _deviceRepository.updateDeviceLastSeen(deviceId, timestamp);
      
      final index = _connectedDevices.indexWhere((d) => d.deviceId == deviceId);
      if (index != -1) {
        _connectedDevices[index] = _connectedDevices[index].copyWith(
          lastSeen: timestamp,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[NetworkVM] Error updating last seen: $e');
    }
  }

  Future<void> updateSignalStrength(String deviceId, int strength) async {
    try {
      await _deviceRepository.updateDeviceSignal(deviceId, strength);
      
      final index = _connectedDevices.indexWhere((d) => d.deviceId == deviceId);
      if (index != -1) {
        _connectedDevices[index] = _connectedDevices[index].copyWith(
          signalStrength: strength,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[NetworkVM] Error updating signal: $e');
    }
  }

  Future<void> clearNetworkLogs() async {
    try {
      for (var log in _networkLogs) {
        if (log.id != null) {
          await _activityRepository.deleteActivityLog(log.id!);
        }
      }
      _networkLogs.clear();
      debugPrint('[NetworkVM] Network logs cleared');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear logs: $e';
      debugPrint('[NetworkVM] Error: $e');
      notifyListeners();
    }
  }

  List<DeviceModel> getDevicesByStatus(String status) {
    return _connectedDevices.where((d) => d.status == status).toList();
  }

  DeviceModel? findDevice(String deviceId) {
    try {
      return _connectedDevices.firstWhere((d) => d.deviceId == deviceId);
    } catch (e) {
      return null;
    }
  }

  List<ActivityLogModel> getRecentLogs(int count) {
    return _networkLogs.take(count).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
