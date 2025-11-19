import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../models/activity_log_model.dart';

/// Data Access Object for activity log operations
/// Handles all database interactions for system activity logging
class ActivityLogDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Log a new event into the database
  Future<int> logEvent(ActivityLogModel log) async {
    final db = await _database.database;
    final id = await db.insert('activity_logs', log.toMap());
    print('[DB-DAO] Activity logged: ID $id, Type: ${log.eventType}');
    return id;
  }

  /// Quick log with just event type and description
  Future<int> quickLog(String eventType, String description) async {
    final log = ActivityLogModel(
      eventType: eventType,
      description: description,
      timestamp: DateTime.now().toIso8601String(),
    );
    return await logEvent(log);
  }

  /// Get all activity logs
  Future<List<ActivityLogModel>> getAllEvents() async {
    final db = await _database.database;
    final maps = await db.query(
      'activity_logs',
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} activity logs');
    return maps.map((map) => ActivityLogModel.fromMap(map)).toList();
  }

  /// Get logs by event type
  Future<List<ActivityLogModel>> getEventsByType(String eventType) async {
    final db = await _database.database;
    final maps = await db.query(
      'activity_logs',
      where: 'eventType = ?',
      whereArgs: [eventType],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} logs of type: $eventType');
    return maps.map((map) => ActivityLogModel.fromMap(map)).toList();
  }

  /// Get recent logs (limited number)
  Future<List<ActivityLogModel>> getRecentEvents(int limit) async {
    final db = await _database.database;
    final maps = await db.query(
      'activity_logs',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    print('[DB-DAO] Retrieved ${maps.length} recent logs');
    return maps.map((map) => ActivityLogModel.fromMap(map)).toList();
  }

  /// Get logs within a time range
  Future<List<ActivityLogModel>> getEventsByTimeRange(
    String startTimestamp,
    String endTimestamp,
  ) async {
    final db = await _database.database;
    final maps = await db.query(
      'activity_logs',
      where: 'timestamp >= ? AND timestamp <= ?',
      whereArgs: [startTimestamp, endTimestamp],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} logs in time range');
    return maps.map((map) => ActivityLogModel.fromMap(map)).toList();
  }

  /// Get a specific log by ID
  Future<ActivityLogModel?> getEvent(int id) async {
    final db = await _database.database;
    final maps = await db.query(
      'activity_logs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    
    if (maps.isEmpty) {
      print('[DB-DAO] Activity log not found: ID $id');
      return null;
    }
    
    print('[DB-DAO] Activity log retrieved: ID $id');
    return ActivityLogModel.fromMap(maps.first);
  }

  /// Delete a specific log
  Future<int> deleteEvent(int id) async {
    final db = await _database.database;
    final count = await db.delete(
      'activity_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
    print('[DB-DAO] Activity log deleted: ID $id');
    return count;
  }

  /// Delete logs by event type
  Future<int> deleteEventsByType(String eventType) async {
    final db = await _database.database;
    final count = await db.delete(
      'activity_logs',
      where: 'eventType = ?',
      whereArgs: [eventType],
    );
    print('[DB-DAO] Deleted $count logs of type: $eventType');
    return count;
  }

  /// Delete old logs (older than specified timestamp)
  Future<int> deleteOldEvents(String beforeTimestamp) async {
    final db = await _database.database;
    final count = await db.delete(
      'activity_logs',
      where: 'timestamp < ?',
      whereArgs: [beforeTimestamp],
    );
    print('[DB-DAO] Deleted $count old logs before: $beforeTimestamp');
    return count;
  }

  /// Delete all logs
  Future<int> deleteAllEvents() async {
    final db = await _database.database;
    final count = await db.delete('activity_logs');
    print('[DB-DAO] All activity logs deleted: $count');
    return count;
  }

  /// Update a log entry
  Future<int> updateEvent(ActivityLogModel log) async {
    final db = await _database.database;
    final count = await db.update(
      'activity_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
    print('[DB-DAO] Activity log updated: ID ${log.id}');
    return count;
  }

  /// Get count of logs by type
  Future<int> getEventCountByType(String eventType) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM activity_logs WHERE eventType = ?',
      [eventType],
    );
    final count = Sqflite.firstIntValue(result) ?? 0;
    print('[DB-DAO] Count of logs for type $eventType: $count');
    return count;
  }

  /// Get total count of all logs
  Future<int> getTotalEventCount() async {
    final db = await _database.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM activity_logs');
    final count = Sqflite.firstIntValue(result) ?? 0;
    print('[DB-DAO] Total activity logs count: $count');
    return count;
  }
}
