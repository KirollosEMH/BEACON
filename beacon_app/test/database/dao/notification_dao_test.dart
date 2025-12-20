import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:beacon_app/database/models/notification_model.dart';

// Generate mocks for Database
@GenerateMocks([Database])
import 'notification_dao_test.mocks.dart';

/// A testable version of NotificationDao that accepts a mock database
class TestableNotificationDao {
  final Database _db;

  TestableNotificationDao(this._db);

  Future<int> insert(NotificationModel notification) async {
    return await _db.insert('notifications', notification.toMap());
  }

  Future<List<NotificationModel>> getAll() async {
    final maps = await _db.query('notifications', orderBy: 'timestamp DESC');
    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  Future<NotificationModel?> getById(String id) async {
    final maps = await _db.query(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return NotificationModel.fromMap(maps.first);
  }

  Future<List<NotificationModel>> getByType(String type) async {
    final maps = await _db.query(
      'notifications',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  Future<List<NotificationModel>> getUnread() async {
    final maps = await _db.query(
      'notifications',
      where: 'isRead = ?',
      whereArgs: [0],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  Future<int> markAsRead(String id) async {
    return await _db.update(
      'notifications',
      {'isRead': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> markAllAsRead() async {
    return await _db.update(
      'notifications',
      {'isRead': 1},
    );
  }

  Future<int> delete(String id) async {
    return await _db.delete(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAll() async {
    return await _db.delete('notifications');
  }

  Future<int> getUnreadCount() async {
    final result = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM notifications WHERE isRead = 0',
    );
    return result.first['count'] as int? ?? 0;
  }
}

void main() {
  late MockDatabase mockDatabase;
  late TestableNotificationDao notificationDao;

  setUp(() {
    mockDatabase = MockDatabase();
    notificationDao = TestableNotificationDao(mockDatabase);
  });

  group('NotificationDao - Insert Operations', () {
    test('insert inserts notification and returns id', () async {
      final notification = NotificationModel(
        id: 'notif_001',
        title: 'Test Notification',
        message: 'Test message content',
        timestamp: DateTime.now().toIso8601String(),
        type: 'emergency',
      );

      when(mockDatabase.insert('notifications', notification.toMap()))
          .thenAnswer((_) async => 1);

      final result = await notificationDao.insert(notification);

      expect(result, 1);
      verify(mockDatabase.insert('notifications', notification.toMap())).called(1);
    });

    test('insert handles different notification types', () async {
      final emergencyNotif = NotificationModel(
        id: 'notif_001',
        title: 'Emergency',
        message: 'Emergency alert!',
        timestamp: DateTime.now().toIso8601String(),
        type: 'emergency',
      );

      final infoNotif = NotificationModel(
        id: 'notif_002',
        title: 'Info',
        message: 'Information message',
        timestamp: DateTime.now().toIso8601String(),
        type: 'info',
      );

      when(mockDatabase.insert('notifications', any))
          .thenAnswer((_) async => 1);

      expect(await notificationDao.insert(emergencyNotif), 1);
      expect(await notificationDao.insert(infoNotif), 1);
    });

    test('insert handles database error', () async {
      final notification = NotificationModel(
        id: 'notif_001',
        title: 'Test',
        message: 'Test message',
        timestamp: DateTime.now().toIso8601String(),
        type: 'info',
      );

      when(mockDatabase.insert('notifications', notification.toMap()))
          .thenThrow(Exception('Database error'));

      expect(
        () => notificationDao.insert(notification),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('NotificationDao - Query Operations', () {
    test('getAll returns all notifications', () async {
      final now = DateTime.now();
      final notificationMaps = [
        {
          'id': 'notif_001',
          'title': 'First',
          'message': 'First message',
          'timestamp': now.toIso8601String(),
          'type': 'emergency',
          'isRead': 0,
        },
        {
          'id': 'notif_002',
          'title': 'Second',
          'message': 'Second message',
          'timestamp': now.subtract(const Duration(hours: 1)).toIso8601String(),
          'type': 'info',
          'isRead': 1,
        },
      ];

      when(mockDatabase.query('notifications', orderBy: 'timestamp DESC'))
          .thenAnswer((_) async => notificationMaps);

      final result = await notificationDao.getAll();

      expect(result.length, 2);
      expect(result[0].title, 'First');
    });

    test('getById returns notification when found', () async {
      final notificationMap = {
        'id': 'notif_001',
        'title': 'Test',
        'message': 'Test message',
        'timestamp': DateTime.now().toIso8601String(),
        'type': 'alert',
        'isRead': 0,
      };

      when(mockDatabase.query(
        'notifications',
        where: 'id = ?',
        whereArgs: ['notif_001'],
        limit: 1,
      )).thenAnswer((_) async => [notificationMap]);

      final result = await notificationDao.getById('notif_001');

      expect(result, isNotNull);
      expect(result!.id, 'notif_001');
    });

    test('getById returns null when not found', () async {
      when(mockDatabase.query(
        'notifications',
        where: 'id = ?',
        whereArgs: ['nonexistent'],
        limit: 1,
      )).thenAnswer((_) async => []);

      final result = await notificationDao.getById('nonexistent');

      expect(result, isNull);
    });

    test('getByType filters by notification type', () async {
      final emergencyMaps = [
        {
          'id': 'notif_001',
          'title': 'Emergency 1',
          'message': 'Message 1',
          'timestamp': DateTime.now().toIso8601String(),
          'type': 'emergency',
          'isRead': 0,
        },
      ];

      when(mockDatabase.query(
        'notifications',
        where: 'type = ?',
        whereArgs: ['emergency'],
        orderBy: 'timestamp DESC',
      )).thenAnswer((_) async => emergencyMaps);

      final result = await notificationDao.getByType('emergency');

      expect(result.length, 1);
      expect(result[0].type, 'emergency');
    });

    test('getUnread returns unread notifications', () async {
      final unreadMaps = [
        {
          'id': 'notif_001',
          'title': 'Unread',
          'message': 'Unread message',
          'timestamp': DateTime.now().toIso8601String(),
          'type': 'info',
          'isRead': 0,
        },
      ];

      when(mockDatabase.query(
        'notifications',
        where: 'isRead = ?',
        whereArgs: [0],
        orderBy: 'timestamp DESC',
      )).thenAnswer((_) async => unreadMaps);

      final result = await notificationDao.getUnread();

      expect(result.length, 1);
      expect(result[0].isRead, 0);
    });
  });

  group('NotificationDao - Update Operations', () {
    test('markAsRead updates notification read status', () async {
      when(mockDatabase.update(
        'notifications',
        {'isRead': 1},
        where: 'id = ?',
        whereArgs: ['notif_001'],
      )).thenAnswer((_) async => 1);

      final result = await notificationDao.markAsRead('notif_001');

      expect(result, 1);
    });

    test('markAsRead returns 0 for non-existent notification', () async {
      when(mockDatabase.update(
        'notifications',
        {'isRead': 1},
        where: 'id = ?',
        whereArgs: ['nonexistent'],
      )).thenAnswer((_) async => 0);

      final result = await notificationDao.markAsRead('nonexistent');

      expect(result, 0);
    });

    test('markAllAsRead updates all notifications', () async {
      when(mockDatabase.update(
        'notifications',
        {'isRead': 1},
      )).thenAnswer((_) async => 10);

      final result = await notificationDao.markAllAsRead();

      expect(result, 10);
    });
  });

  group('NotificationDao - Delete Operations', () {
    test('delete removes notification', () async {
      when(mockDatabase.delete(
        'notifications',
        where: 'id = ?',
        whereArgs: ['notif_001'],
      )).thenAnswer((_) async => 1);

      final result = await notificationDao.delete('notif_001');

      expect(result, 1);
    });

    test('delete returns 0 for non-existent notification', () async {
      when(mockDatabase.delete(
        'notifications',
        where: 'id = ?',
        whereArgs: ['nonexistent'],
      )).thenAnswer((_) async => 0);

      final result = await notificationDao.delete('nonexistent');

      expect(result, 0);
    });

    test('deleteAll removes all notifications', () async {
      when(mockDatabase.delete('notifications'))
          .thenAnswer((_) async => 25);

      final result = await notificationDao.deleteAll();

      expect(result, 25);
    });
  });

  group('NotificationDao - Count Operations', () {
    test('getUnreadCount returns count of unread notifications', () async {
      when(mockDatabase.rawQuery(
        'SELECT COUNT(*) as count FROM notifications WHERE isRead = 0',
      )).thenAnswer((_) async => [{'count': 5}]);

      final result = await notificationDao.getUnreadCount();

      expect(result, 5);
    });

    test('getUnreadCount returns 0 when all read', () async {
      when(mockDatabase.rawQuery(
        'SELECT COUNT(*) as count FROM notifications WHERE isRead = 0',
      )).thenAnswer((_) async => [{'count': 0}]);

      final result = await notificationDao.getUnreadCount();

      expect(result, 0);
    });
  });

  group('NotificationDao - Edge Cases', () {
    test('handles long message content', () async {
      final longMessage = 'A' * 50000;
      final notification = NotificationModel(
        id: 'notif_001',
        title: 'Long',
        message: longMessage,
        timestamp: DateTime.now().toIso8601String(),
        type: 'info',
      );

      when(mockDatabase.insert('notifications', notification.toMap()))
          .thenAnswer((_) async => 1);

      final result = await notificationDao.insert(notification);

      expect(result, 1);
    });

    test('handles special characters in message', () async {
      final notification = NotificationModel(
        id: 'notif_001',
        title: "O'Brien's Alert",
        message: 'Line1\nLine2\tTab & <Special>',
        timestamp: DateTime.now().toIso8601String(),
        type: 'alert',
      );

      when(mockDatabase.insert('notifications', notification.toMap()))
          .thenAnswer((_) async => 1);

      final result = await notificationDao.insert(notification);

      expect(result, 1);
    });

    test('handles unicode/emoji in messages', () async {
      final notification = NotificationModel(
        id: 'notif_001',
        title: '🔔 通知',
        message: '緊急連絡 🚨',
        timestamp: DateTime.now().toIso8601String(),
        type: 'emergency',
      );

      when(mockDatabase.insert('notifications', notification.toMap()))
          .thenAnswer((_) async => 1);

      final result = await notificationDao.insert(notification);

      expect(result, 1);
    });
  });
}
