import '../dao/device_dao.dart';
import '../models/device_model.dart';

/// Repository for device operations
/// Provides business logic layer between ViewModels and DAO
class DeviceRepository {
  final DeviceDao _deviceDao = DeviceDao();

  /// Add or update a device
  Future<void> saveDevice(DeviceModel device) async {
    await _deviceDao.insertDevice(device);
  }

  /// Get all devices
  Future<List<DeviceModel>> getAllDevices() async {
    return await _deviceDao.getDevices();
  }

  /// Get a specific device by ID
  Future<DeviceModel?> getDevice(String deviceId) async {
    return await _deviceDao.getDevice(deviceId);
  }

  /// Get online devices
  Future<List<DeviceModel>> getOnlineDevices() async {
    return await _deviceDao.getDevicesByStatus('online');
  }

  /// Get offline devices
  Future<List<DeviceModel>> getOfflineDevices() async {
    return await _deviceDao.getDevicesByStatus('offline');
  }

  /// Update device's last seen timestamp
  Future<void> updateDeviceLastSeen(String deviceId, String timestamp) async {
    await _deviceDao.updateLastSeen(deviceId, timestamp);
  }

  /// Update device signal strength
  Future<void> updateDeviceSignal(String deviceId, int signalStrength) async {
    await _deviceDao.updateSignalStrength(deviceId, signalStrength);
  }

  /// Update device status
  Future<void> updateDeviceStatus(String deviceId, String status) async {
    await _deviceDao.updateDeviceStatus(deviceId, status);
  }

  /// Update entire device
  Future<void> updateDevice(DeviceModel device) async {
    await _deviceDao.updateDevice(device);
  }

  /// Remove a device
  Future<void> removeDevice(String deviceId) async {
    await _deviceDao.deleteDevice(deviceId);
  }

  /// Remove all devices
  Future<void> removeAllDevices() async {
    await _deviceDao.deleteAllDevices();
  }

  /// Check if device exists
  Future<bool> deviceExists(String deviceId) async {
    final device = await _deviceDao.getDevice(deviceId);
    return device != null;
  }

  /// Get devices with strong signal (strength >= threshold)
  Future<List<DeviceModel>> getDevicesWithStrongSignal(int threshold) async {
    final allDevices = await _deviceDao.getDevices();
    return allDevices.where((device) => device.signalStrength >= threshold).toList();
  }
}
