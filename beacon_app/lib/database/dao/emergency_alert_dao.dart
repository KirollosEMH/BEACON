import '../app_database.dart';
import '../models/emergency_alert_model.dart';

class EmergencyAlertDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Insert a new alert
  Future<int> insert(EmergencyAlertModel alert) async {
    final db = await _database.database;
    final id = await db.insert('emergency_alerts', alert.toMap());
    return id;
  }

  /// Get all alerts
  Future<List<EmergencyAlertModel>> getAll() async {
    final db = await _database.database;
    final maps = await db.query('emergency_alerts', orderBy: 'timestamp DESC');
    return maps.map((map) => EmergencyAlertModel.fromMap(map)).toList();
  }

  /// Get alerts by type
  Future<List<EmergencyAlertModel>> getByType(String alertType) async {
    final db = await _database.database;
    final maps = await db.query(
      'emergency_alerts',
      where: 'alertType = ?',
      whereArgs: [alertType],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => EmergencyAlertModel.fromMap(map)).toList();
  }

  /// Get alerts by room
  Future<List<EmergencyAlertModel>> getByRoom(String roomId) async {
    final db = await _database.database;
    final maps = await db.query(
      'emergency_alerts',
      where: 'roomId = ?',
      whereArgs: [roomId],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => EmergencyAlertModel.fromMap(map)).toList();
  }

  /// Get unacknowledged alerts
  Future<List<EmergencyAlertModel>> getUnacknowledged() async {
    final db = await _database.database;
    final maps = await db.query(
      'emergency_alerts',
      where: 'acknowledged = ?',
      whereArgs: [0],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => EmergencyAlertModel.fromMap(map)).toList();
  }

  /// Get recent alerts (last 24 hours)
  Future<List<EmergencyAlertModel>> getRecent() async {
    final db = await _database.database;
    final oneDayAgo = DateTime.now().subtract(const Duration(hours: 24)).toIso8601String();
    final maps = await db.query(
      'emergency_alerts',
      where: 'timestamp > ?',
      whereArgs: [oneDayAgo],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => EmergencyAlertModel.fromMap(map)).toList();
  }

  /// Acknowledge an alert
  Future<int> acknowledge(int id) async {
    final db = await _database.database;
    return await db.update(
      'emergency_alerts',
      {'acknowledged': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete an alert
  Future<int> delete(int id) async {
    final db = await _database.database;
    return await db.delete(
      'emergency_alerts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete all alerts
  Future<int> deleteAll() async {
    final db = await _database.database;
    return await db.delete('emergency_alerts');
  }
}
