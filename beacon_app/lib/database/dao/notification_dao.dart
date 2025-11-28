import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../models/notification_model.dart';

/// Data Access Object for notification operations
/// Handles all database interactions for notifications
class NotificationDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Insert a new notification
  Future<int> insertNotification(NotificationModel notification) async {
    final db = await _database.database;
    final result = await db.insert(
      'notifications',
      notification.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    print('[DB-DAO] Notification inserted: ${notification.id}');
    return result;
  }

  /// Get all notifications
  Future<List<NotificationModel>> getAllNotifications() async {
    final db = await _database.database;
    final maps = await db.query(
      'notifications',
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} notifications');
    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  /// Get unread notifications
  Future<List<NotificationModel>> getUnreadNotifications() async {
    final db = await _database.database;
    final maps = await db.query(
      'notifications',
      where: 'isRead = ?',
      whereArgs: [0],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} unread notifications');
    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  /// Get notifications by type
  Future<List<NotificationModel>> getNotificationsByType(String type) async {
    final db = await _database.database;
    final maps = await db.query(
      'notifications',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} notifications of type: $type');
    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  /// Get a specific notification by ID
  Future<NotificationModel?> getNotification(String id) async {
    final db = await _database.database;
    final maps = await db.query(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) {
      print('[DB-DAO] Notification not found: $id');
      return null;
    }
    print('[DB-DAO] Retrieved notification: $id');
    return NotificationModel.fromMap(maps.first);
  }

  /// Mark a notification as read
  Future<int> markAsRead(String id) async {
    final db = await _database.database;
    final result = await db.update(
      'notifications',
      {'isRead': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
    print('[DB-DAO] Notification marked as read: $id');
    return result;
  }

  /// Mark all notifications as read
  Future<int> markAllAsRead() async {
    final db = await _database.database;
    final result = await db.update(
      'notifications',
      {'isRead': 1},
      where: 'isRead = ?',
      whereArgs: [0],
    );
    print('[DB-DAO] Marked $result notifications as read');
    return result;
  }

  /// Update a notification
  Future<int> updateNotification(NotificationModel notification) async {
    final db = await _database.database;
    final result = await db.update(
      'notifications',
      notification.toMap(),
      where: 'id = ?',
      whereArgs: [notification.id],
    );
    print('[DB-DAO] Notification updated: ${notification.id}');
    return result;
  }

  /// Delete a notification
  Future<int> deleteNotification(String id) async {
    final db = await _database.database;
    final result = await db.delete(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
    print('[DB-DAO] Notification deleted: $id');
    return result;
  }

  /// Delete all notifications
  Future<int> deleteAllNotifications() async {
    final db = await _database.database;
    final result = await db.delete('notifications');
    print('[DB-DAO] Deleted $result notifications');
    return result;
  }

  /// Delete old notifications (older than specified timestamp)
  Future<int> deleteOldNotifications(String beforeTimestamp) async {
    final db = await _database.database;
    final result = await db.delete(
      'notifications',
      where: 'timestamp < ?',
      whereArgs: [beforeTimestamp],
    );
    print('[DB-DAO] Deleted $result old notifications');
    return result;
  }

  /// Get unread count
  Future<int> getUnreadCount() async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM notifications WHERE isRead = 0',
    );
    final count = Sqflite.firstIntValue(result) ?? 0;
    print('[DB-DAO] Unread notification count: $count');
    return count;
  }

  /// Get count by type
  Future<int> getCountByType(String type) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM notifications WHERE type = ?',
      [type],
    );
    final count = Sqflite.firstIntValue(result) ?? 0;
    print('[DB-DAO] Notification count for type $type: $count');
    return count;
  }
}
