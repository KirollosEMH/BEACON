import 'package:flutter/foundation.dart';
import '../models/device_model.dart';
import '../repositories/device_repository.dart';

/// ViewModel for device management
/// Handles UI state and business logic for nearby devices
class DeviceViewModel extends ChangeNotifier {
  final DeviceRepository _repository = DeviceRepository();

  List<DeviceModel> _devices = [];
  bool _isLoading = false;
  String? _error;

  List<DeviceModel> get devices => _devices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get online devices only
  List<DeviceModel> get onlineDevices =>
      _devices.where((device) => device.status == 'online').toList();

  /// Get offline devices only
  List<DeviceModel> get offlineDevices =>
      _devices.where((device) => device.status == 'offline').toList();

  /// Get device count
  int get deviceCount => _devices.length;

  /// Load all devices from database
  Future<void> loadDevices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _devices = await _repository.getAllDevices();
      debugPrint('[DeviceVM] Loaded ${_devices.length} devices');
    } catch (e) {
      _error = 'Failed to load devices: $e';
      debugPrint('[DeviceVM] Error loading devices: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add or update a device
  Future<void> saveDevice(DeviceModel device) async {
    try {
      await _repository.saveDevice(device);
      await loadDevices();
      debugPrint('[DeviceVM] Device saved: ${device.deviceId}');
    } catch (e) {
      _error = 'Failed to save device: $e';
      debugPrint('[DeviceVM] Error saving device: $e');
      notifyListeners();
    }
  }

  /// Update device's last seen timestamp
  Future<void> refreshDevice(String deviceId) async {
    try {
      final timestamp = DateTime.now().toIso8601String();
      await _repository.updateDeviceLastSeen(deviceId, timestamp);
      await loadDevices();
      debugPrint('[DeviceVM] Device refreshed: $deviceId');
    } catch (e) {
      _error = 'Failed to refresh device: $e';
      debugPrint('[DeviceVM] Error refreshing device: $e');
      notifyListeners();
    }
  }

  /// Update device signal strength
  Future<void> updateSignalStrength(String deviceId, int signalStrength) async {
    try {
      await _repository.updateDeviceSignal(deviceId, signalStrength);
      await loadDevices();
      debugPrint('[DeviceVM] Signal updated for $deviceId: $signalStrength');
    } catch (e) {
      _error = 'Failed to update signal: $e';
      debugPrint('[DeviceVM] Error updating signal: $e');
      notifyListeners();
    }
  }

  /// Update device status
  Future<void> updateDeviceStatus(String deviceId, String status) async {
    try {
      await _repository.updateDeviceStatus(deviceId, status);
      await loadDevices();
      debugPrint('[DeviceVM] Status updated for $deviceId: $status');
    } catch (e) {
      _error = 'Failed to update status: $e';
      debugPrint('[DeviceVM] Error updating status: $e');
      notifyListeners();
    }
  }

  /// Remove a device
  Future<void> removeDevice(String deviceId) async {
    try {
      await _repository.removeDevice(deviceId);
      _devices.removeWhere((device) => device.deviceId == deviceId);
      debugPrint('[DeviceVM] Device removed: $deviceId');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to remove device: $e';
      debugPrint('[DeviceVM] Error removing device: $e');
      notifyListeners();
    }
  }

  /// Remove all devices
  Future<void> clearAllDevices() async {
    try {
      await _repository.removeAllDevices();
      _devices.clear();
      debugPrint('[DeviceVM] All devices cleared');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear devices: $e';
      debugPrint('[DeviceVM] Error clearing devices: $e');
      notifyListeners();
    }
  }

  /// Find a device by ID
  DeviceModel? findDevice(String deviceId) {
    try {
      return _devices.firstWhere((device) => device.deviceId == deviceId);
    } catch (e) {
      return null;
    }
  }

  /// Check if device exists
  bool deviceExists(String deviceId) {
    return _devices.any((device) => device.deviceId == deviceId);
  }

  /// Get devices with strong signal
  List<DeviceModel> getStrongSignalDevices(int threshold) {
    return _devices.where((device) => device.signalStrength >= threshold).toList();
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
