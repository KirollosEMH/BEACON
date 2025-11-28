import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../models/device_model.dart';

/// Data Access Object for device operations
/// Handles all database interactions for nearby devices
class DeviceDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Insert a new device into the database
  Future<void> insertDevice(DeviceModel device) async {
    final db = await _database.database;
    await db.insert(
      'devices',
      device.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    print('[DB-DAO] Device inserted: ${device.deviceId}');
  }

  /// Update the last seen timestamp for a device
  Future<int> updateLastSeen(String deviceId, String lastSeen) async {
    final db = await _database.database;
    final count = await db.update(
      'devices',
      {'lastSeen': lastSeen},
      where: 'deviceId = ?',
      whereArgs: [deviceId],
    );
    print('[DB-DAO] Device last seen updated: $deviceId');
    return count;
  }

  /// Update device signal strength
  Future<int> updateSignalStrength(String deviceId, int signalStrength) async {
    final db = await _database.database;
    final count = await db.update(
      'devices',
      {'signalStrength': signalStrength},
      where: 'deviceId = ?',
      whereArgs: [deviceId],
    );
    print('[DB-DAO] Device signal strength updated: $deviceId');
    return count;
  }

  /// Update device status
  Future<int> updateDeviceStatus(String deviceId, String status) async {
    final db = await _database.database;
    final count = await db.update(
      'devices',
      {'status': status},
      where: 'deviceId = ?',
      whereArgs: [deviceId],
    );
    print('[DB-DAO] Device status updated: $deviceId to $status');
    return count;
  }

  /// Get all devices from the database
  Future<List<DeviceModel>> getDevices() async {
    final db = await _database.database;
    final maps = await db.query('devices', orderBy: 'lastSeen DESC');
    print('[DB-DAO] Retrieved ${maps.length} devices');
    return maps.map((map) => DeviceModel.fromMap(map)).toList();
  }

  /// Get a specific device by ID
  Future<DeviceModel?> getDevice(String deviceId) async {
    final db = await _database.database;
    final maps = await db.query(
      'devices',
      where: 'deviceId = ?',
      whereArgs: [deviceId],
      limit: 1,
    );
    
    if (maps.isEmpty) {
      print('[DB-DAO] Device not found: $deviceId');
      return null;
    }
    
    print('[DB-DAO] Device retrieved: $deviceId');
    return DeviceModel.fromMap(maps.first);
  }

  /// Get devices by status
  Future<List<DeviceModel>> getDevicesByStatus(String status) async {
    final db = await _database.database;
    final maps = await db.query(
      'devices',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'lastSeen DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} devices with status: $status');
    return maps.map((map) => DeviceModel.fromMap(map)).toList();
  }

  /// Delete a device from the database
  Future<int> deleteDevice(String deviceId) async {
    final db = await _database.database;
    final count = await db.delete(
      'devices',
      where: 'deviceId = ?',
      whereArgs: [deviceId],
    );
    print('[DB-DAO] Device deleted: $deviceId');
    return count;
  }

  /// Delete all devices
  Future<int> deleteAllDevices() async {
    final db = await _database.database;
    final count = await db.delete('devices');
    print('[DB-DAO] All devices deleted: $count');
    return count;
  }

  /// Update entire device record
  Future<int> updateDevice(DeviceModel device) async {
    final db = await _database.database;
    final count = await db.update(
      'devices',
      device.toMap(),
      where: 'deviceId = ?',
      whereArgs: [device.deviceId],
    );
    print('[DB-DAO] Device updated: ${device.deviceId}');
    return count;
  }
}
