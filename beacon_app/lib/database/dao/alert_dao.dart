import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../models/alert_model.dart';

/// Data Access Object for alert operations
/// Handles all database interactions for emergency alerts
class AlertDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Insert a new alert into the database
  Future<int> insertAlert(AlertModel alert) async {
    final db = await _database.database;
    final id = await db.insert('alerts', alert.toMap());
    print('[DB-DAO] Alert inserted: ID $id, Type: ${alert.alertType}, Priority: ${alert.priority}');
    return id;
  }

  /// Get all alerts from the database
  Future<List<AlertModel>> getAlerts() async {
    final db = await _database.database;
    final maps = await db.query(
      'alerts',
      orderBy: 'priority DESC, timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} alerts');
    return maps.map((map) => AlertModel.fromMap(map)).toList();
  }

  /// Get alerts by type
  Future<List<AlertModel>> getAlertsByType(String alertType) async {
    final db = await _database.database;
    final maps = await db.query(
      'alerts',
      where: 'alertType = ?',
      whereArgs: [alertType],
      orderBy: 'priority DESC, timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} alerts of type: $alertType');
    return maps.map((map) => AlertModel.fromMap(map)).toList();
  }

  /// Get alerts by priority level
  Future<List<AlertModel>> getAlertsByPriority(int minPriority) async {
    final db = await _database.database;
    final maps = await db.query(
      'alerts',
      where: 'priority >= ?',
      whereArgs: [minPriority],
      orderBy: 'priority DESC, timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} alerts with priority >= $minPriority');
    return maps.map((map) => AlertModel.fromMap(map)).toList();
  }

  /// Get alerts from a specific sender
  Future<List<AlertModel>> getAlertsFromSender(String senderDeviceId) async {
    final db = await _database.database;
    final maps = await db.query(
      'alerts',
      where: 'senderDeviceId = ?',
      whereArgs: [senderDeviceId],
      orderBy: 'priority DESC, timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} alerts from sender: $senderDeviceId');
    return maps.map((map) => AlertModel.fromMap(map)).toList();
  }

  /// Get critical alerts (priority >= 3)
  Future<List<AlertModel>> getCriticalAlerts() async {
    return await getAlertsByPriority(3);
  }

  /// Get high priority alerts (priority >= 2)
  Future<List<AlertModel>> getHighPriorityAlerts() async {
    return await getAlertsByPriority(2);
  }

  /// Get a specific alert by ID
  Future<AlertModel?> getAlert(int id) async {
    final db = await _database.database;
    final maps = await db.query(
      'alerts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    
    if (maps.isEmpty) {
      print('[DB-DAO] Alert not found: ID $id');
      return null;
    }
    
    print('[DB-DAO] Alert retrieved: ID $id');
    return AlertModel.fromMap(maps.first);
  }

  /// Update an alert
  Future<int> updateAlert(AlertModel alert) async {
    final db = await _database.database;
    final count = await db.update(
      'alerts',
      alert.toMap(),
      where: 'id = ?',
      whereArgs: [alert.id],
    );
    print('[DB-DAO] Alert updated: ID ${alert.id}');
    return count;
  }

  /// Update alert priority
  Future<int> updateAlertPriority(int id, int priority) async {
    final db = await _database.database;
    final count = await db.update(
      'alerts',
      {'priority': priority},
      where: 'id = ?',
      whereArgs: [id],
    );
    print('[DB-DAO] Alert priority updated: ID $id to $priority');
    return count;
  }

  /// Delete an alert
  Future<int> deleteAlert(int id) async {
    final db = await _database.database;
    final count = await db.delete(
      'alerts',
      where: 'id = ?',
      whereArgs: [id],
    );
    print('[DB-DAO] Alert deleted: ID $id');
    return count;
  }

  /// Delete alerts by type
  Future<int> deleteAlertsByType(String alertType) async {
    final db = await _database.database;
    final count = await db.delete(
      'alerts',
      where: 'alertType = ?',
      whereArgs: [alertType],
    );
    print('[DB-DAO] Deleted $count alerts of type: $alertType');
    return count;
  }

  /// Delete old alerts (older than specified timestamp)
  Future<int> deleteOldAlerts(String beforeTimestamp) async {
    final db = await _database.database;
    final count = await db.delete(
      'alerts',
      where: 'timestamp < ?',
      whereArgs: [beforeTimestamp],
    );
    print('[DB-DAO] Deleted $count old alerts before: $beforeTimestamp');
    return count;
  }

  /// Delete all alerts
  Future<int> deleteAllAlerts() async {
    final db = await _database.database;
    final count = await db.delete('alerts');
    print('[DB-DAO] All alerts deleted: $count');
    return count;
  }

  /// Get recent alerts (limit number)
  Future<List<AlertModel>> getRecentAlerts(int limit) async {
    final db = await _database.database;
    final maps = await db.query(
      'alerts',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    print('[DB-DAO] Retrieved ${maps.length} recent alerts');
    return maps.map((map) => AlertModel.fromMap(map)).toList();
  }
}
