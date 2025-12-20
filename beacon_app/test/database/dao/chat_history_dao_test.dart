import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:beacon_app/database/models/chat_history_model.dart';

// Generate mocks for Database
@GenerateMocks([Database])
import 'chat_history_dao_test.mocks.dart';

/// A testable version of ChatHistoryDao that accepts a mock database
class TestableChatHistoryDao {
  final Database _db;

  TestableChatHistoryDao(this._db);

  Future<int> insert(ChatHistoryModel message) async {
    return await _db.insert('chat_history', message.toMap());
  }

  Future<List<ChatHistoryModel>> getMessagesByRoom(String roomId) async {
    final maps = await _db.query(
      'chat_history',
      where: 'roomId = ?',
      whereArgs: [roomId],
      orderBy: 'timestamp ASC',
    );
    return maps.map((map) => ChatHistoryModel.fromMap(map)).toList();
  }

  Future<List<ChatHistoryModel>> getAllMessages() async {
    final maps = await _db.query('chat_history', orderBy: 'timestamp DESC');
    return maps.map((map) => ChatHistoryModel.fromMap(map)).toList();
  }

  Future<List<ChatHistoryModel>> getRecentMessages(String roomId, {int limit = 50}) async {
    final maps = await _db.query(
      'chat_history',
      where: 'roomId = ?',
      whereArgs: [roomId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map((map) => ChatHistoryModel.fromMap(map)).toList().reversed.toList();
  }

  Future<List<Map<String, dynamic>>> getRoomSummaries() async {
    return await _db.rawQuery('''
      SELECT roomId, roomName, MAX(timestamp) as lastMessageTime,
             COUNT(*) as messageCount
      FROM chat_history
      GROUP BY roomId
      ORDER BY lastMessageTime DESC
    ''');
  }

  Future<int> deleteByRoom(String roomId) async {
    return await _db.delete(
      'chat_history',
      where: 'roomId = ?',
      whereArgs: [roomId],
    );
  }

  Future<int> markAsSynced(int messageId) async {
    return await _db.update(
      'chat_history',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [messageId],
    );
  }

  Future<List<ChatHistoryModel>> getUnsyncedMessages() async {
    final maps = await _db.query(
      'chat_history',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'timestamp ASC',
    );
    return maps.map((map) => ChatHistoryModel.fromMap(map)).toList();
  }

  Future<int> deleteMessage(int id) async {
    return await _db.delete(
      'chat_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllMessages() async {
    return await _db.delete('chat_history');
  }

  Future<int> getMessageCountByRoom(String roomId) async {
    final result = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM chat_history WHERE roomId = ?',
      [roomId],
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<ChatHistoryModel?> getLastMessageByRoom(String roomId) async {
    final maps = await _db.query(
      'chat_history',
      where: 'roomId = ?',
      whereArgs: [roomId],
      orderBy: 'timestamp DESC',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ChatHistoryModel.fromMap(maps.first);
  }
}

void main() {
  late MockDatabase mockDatabase;
  late TestableChatHistoryDao chatHistoryDao;

  setUp(() {
    mockDatabase = MockDatabase();
    chatHistoryDao = TestableChatHistoryDao(mockDatabase);
  });

  group('ChatHistoryDao - Insert Operations', () {
    test('insert inserts message and returns id', () async {
      final message = ChatHistoryModel(
        roomId: 'ROOM123',
        roomName: 'Test Room',
        senderName: 'John',
        message: 'Hello, world!',
        messageType: 'text',
        isOwnMessage: true,
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('chat_history', message.toMap()))
          .thenAnswer((_) async => 1);

      final result = await chatHistoryDao.insert(message);

      expect(result, 1);
      verify(mockDatabase.insert('chat_history', message.toMap())).called(1);
    });

    test('insert handles all message types', () async {
      final textMessage = ChatHistoryModel(
        roomId: 'ROOM1',
        roomName: 'Room',
        senderName: 'User',
        message: 'Text message',
        messageType: 'text',
        isOwnMessage: true,
        timestamp: DateTime.now(),
      );

      final emergencyMessage = ChatHistoryModel(
        roomId: 'ROOM1',
        roomName: 'Room',
        senderName: 'User',
        message: 'Emergency alert!',
        messageType: 'emergency',
        isOwnMessage: false,
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('chat_history', any))
          .thenAnswer((_) async => 1);

      expect(await chatHistoryDao.insert(textMessage), 1);
      expect(await chatHistoryDao.insert(emergencyMessage), 1);
    });

    test('insert handles database error', () async {
      final message = ChatHistoryModel(
        roomId: 'ROOM123',
        roomName: 'Test Room',
        senderName: 'John',
        message: 'Hello',
        messageType: 'text',
        isOwnMessage: true,
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('chat_history', message.toMap()))
          .thenThrow(Exception('Database error'));

      expect(
        () => chatHistoryDao.insert(message),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('ChatHistoryDao - Query Operations', () {
    test('getMessagesByRoom returns messages for specific room', () async {
      final now = DateTime.now();
      final messageMaps = [
        {
          'id': 1,
          'roomId': 'ROOM123',
          'roomName': 'Test Room',
          'senderName': 'John',
          'senderPhone': null,
          'message': 'First message',
          'messageType': 'text',
          'isOwnMessage': 1,
          'timestamp': now.subtract(const Duration(minutes: 10)).toIso8601String(),
          'synced': 1,
        },
        {
          'id': 2,
          'roomId': 'ROOM123',
          'roomName': 'Test Room',
          'senderName': 'Jane',
          'senderPhone': null,
          'message': 'Second message',
          'messageType': 'text',
          'isOwnMessage': 0,
          'timestamp': now.toIso8601String(),
          'synced': 1,
        },
      ];

      when(mockDatabase.query(
        'chat_history',
        where: 'roomId = ?',
        whereArgs: ['ROOM123'],
        orderBy: 'timestamp ASC',
      )).thenAnswer((_) async => messageMaps);

      final result = await chatHistoryDao.getMessagesByRoom('ROOM123');

      expect(result.length, 2);
      expect(result[0].message, 'First message');
      expect(result[1].message, 'Second message');
    });

    test('getMessagesByRoom returns empty list for non-existent room', () async {
      when(mockDatabase.query(
        'chat_history',
        where: 'roomId = ?',
        whereArgs: ['NONEXISTENT'],
        orderBy: 'timestamp ASC',
      )).thenAnswer((_) async => []);

      final result = await chatHistoryDao.getMessagesByRoom('NONEXISTENT');

      expect(result, isEmpty);
    });

    test('getAllMessages returns all messages', () async {
      final now = DateTime.now();
      final messageMaps = [
        {
          'id': 1,
          'roomId': 'ROOM1',
          'roomName': 'Room 1',
          'senderName': 'User',
          'senderPhone': null,
          'message': 'Message 1',
          'messageType': 'text',
          'isOwnMessage': 1,
          'timestamp': now.toIso8601String(),
          'synced': 1,
        },
        {
          'id': 2,
          'roomId': 'ROOM2',
          'roomName': 'Room 2',
          'senderName': 'User',
          'senderPhone': null,
          'message': 'Message 2',
          'messageType': 'text',
          'isOwnMessage': 1,
          'timestamp': now.subtract(const Duration(hours: 1)).toIso8601String(),
          'synced': 1,
        },
      ];

      when(mockDatabase.query('chat_history', orderBy: 'timestamp DESC'))
          .thenAnswer((_) async => messageMaps);

      final result = await chatHistoryDao.getAllMessages();

      expect(result.length, 2);
    });

    test('getRecentMessages returns limited messages in correct order', () async {
      final now = DateTime.now();
      final messageMaps = [
        {
          'id': 5,
          'roomId': 'ROOM123',
          'roomName': 'Room',
          'senderName': 'User',
          'senderPhone': null,
          'message': 'Latest',
          'messageType': 'text',
          'isOwnMessage': 1,
          'timestamp': now.toIso8601String(),
          'synced': 1,
        },
        {
          'id': 4,
          'roomId': 'ROOM123',
          'roomName': 'Room',
          'senderName': 'User',
          'senderPhone': null,
          'message': 'Previous',
          'messageType': 'text',
          'isOwnMessage': 1,
          'timestamp': now.subtract(const Duration(minutes: 5)).toIso8601String(),
          'synced': 1,
        },
      ];

      when(mockDatabase.query(
        'chat_history',
        where: 'roomId = ?',
        whereArgs: ['ROOM123'],
        orderBy: 'timestamp DESC',
        limit: 10,
      )).thenAnswer((_) async => messageMaps);

      final result = await chatHistoryDao.getRecentMessages('ROOM123', limit: 10);

      expect(result.length, 2);
      // Should be reversed to ASC order
      expect(result[0].message, 'Previous');
      expect(result[1].message, 'Latest');
    });

    test('getLastMessageByRoom returns last message', () async {
      final now = DateTime.now();
      final messageMap = {
        'id': 10,
        'roomId': 'ROOM123',
        'roomName': 'Room',
        'senderName': 'User',
        'senderPhone': null,
        'message': 'Last message',
        'messageType': 'text',
        'isOwnMessage': 1,
        'timestamp': now.toIso8601String(),
        'synced': 1,
      };

      when(mockDatabase.query(
        'chat_history',
        where: 'roomId = ?',
        whereArgs: ['ROOM123'],
        orderBy: 'timestamp DESC',
        limit: 1,
      )).thenAnswer((_) async => [messageMap]);

      final result = await chatHistoryDao.getLastMessageByRoom('ROOM123');

      expect(result, isNotNull);
      expect(result!.message, 'Last message');
    });

    test('getLastMessageByRoom returns null when no messages', () async {
      when(mockDatabase.query(
        'chat_history',
        where: 'roomId = ?',
        whereArgs: ['EMPTY'],
        orderBy: 'timestamp DESC',
        limit: 1,
      )).thenAnswer((_) async => []);

      final result = await chatHistoryDao.getLastMessageByRoom('EMPTY');

      expect(result, isNull);
    });
  });

  group('ChatHistoryDao - Room Summaries', () {
    test('getRoomSummaries returns aggregated room data', () async {
      final summaries = [
        {
          'roomId': 'ROOM1',
          'roomName': 'Room 1',
          'lastMessageTime': '2024-01-15T12:00:00.000',
          'messageCount': 50,
        },
        {
          'roomId': 'ROOM2',
          'roomName': 'Room 2',
          'lastMessageTime': '2024-01-14T10:00:00.000',
          'messageCount': 25,
        },
      ];

      when(mockDatabase.rawQuery('''
      SELECT roomId, roomName, MAX(timestamp) as lastMessageTime,
             COUNT(*) as messageCount
      FROM chat_history
      GROUP BY roomId
      ORDER BY lastMessageTime DESC
    ''')).thenAnswer((_) async => summaries);

      final result = await chatHistoryDao.getRoomSummaries();

      expect(result.length, 2);
      expect(result[0]['messageCount'], 50);
      expect(result[1]['messageCount'], 25);
    });

    test('getRoomSummaries returns empty list when no rooms', () async {
      when(mockDatabase.rawQuery(any)).thenAnswer((_) async => []);

      final result = await chatHistoryDao.getRoomSummaries();

      expect(result, isEmpty);
    });
  });

  group('ChatHistoryDao - Sync Operations', () {
    test('markAsSynced updates message sync status', () async {
      when(mockDatabase.update(
        'chat_history',
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await chatHistoryDao.markAsSynced(1);

      expect(result, 1);
    });

    test('getUnsyncedMessages returns unsynced messages', () async {
      final now = DateTime.now();
      final unsyncedMaps = [
        {
          'id': 1,
          'roomId': 'ROOM1',
          'roomName': 'Room',
          'senderName': 'User',
          'senderPhone': null,
          'message': 'Unsynced message',
          'messageType': 'text',
          'isOwnMessage': 1,
          'timestamp': now.toIso8601String(),
          'synced': 0,
        },
      ];

      when(mockDatabase.query(
        'chat_history',
        where: 'synced = ?',
        whereArgs: [0],
        orderBy: 'timestamp ASC',
      )).thenAnswer((_) async => unsyncedMaps);

      final result = await chatHistoryDao.getUnsyncedMessages();

      expect(result.length, 1);
      expect(result[0].synced, false);
    });

    test('getUnsyncedMessages returns empty list when all synced', () async {
      when(mockDatabase.query(
        'chat_history',
        where: 'synced = ?',
        whereArgs: [0],
        orderBy: 'timestamp ASC',
      )).thenAnswer((_) async => []);

      final result = await chatHistoryDao.getUnsyncedMessages();

      expect(result, isEmpty);
    });
  });

  group('ChatHistoryDao - Delete Operations', () {
    test('deleteByRoom deletes all messages for room', () async {
      when(mockDatabase.delete(
        'chat_history',
        where: 'roomId = ?',
        whereArgs: ['ROOM123'],
      )).thenAnswer((_) async => 25);

      final result = await chatHistoryDao.deleteByRoom('ROOM123');

      expect(result, 25);
    });

    test('deleteByRoom returns 0 for non-existent room', () async {
      when(mockDatabase.delete(
        'chat_history',
        where: 'roomId = ?',
        whereArgs: ['NONEXISTENT'],
      )).thenAnswer((_) async => 0);

      final result = await chatHistoryDao.deleteByRoom('NONEXISTENT');

      expect(result, 0);
    });

    test('deleteMessage deletes single message', () async {
      when(mockDatabase.delete(
        'chat_history',
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await chatHistoryDao.deleteMessage(1);

      expect(result, 1);
    });

    test('deleteAllMessages clears all messages', () async {
      when(mockDatabase.delete('chat_history'))
          .thenAnswer((_) async => 100);

      final result = await chatHistoryDao.deleteAllMessages();

      expect(result, 100);
    });
  });

  group('ChatHistoryDao - Count Operations', () {
    test('getMessageCountByRoom returns message count', () async {
      when(mockDatabase.rawQuery(
        'SELECT COUNT(*) as count FROM chat_history WHERE roomId = ?',
        ['ROOM123'],
      )).thenAnswer((_) async => [{'count': 42}]);

      final result = await chatHistoryDao.getMessageCountByRoom('ROOM123');

      expect(result, 42);
    });

    test('getMessageCountByRoom returns 0 for empty room', () async {
      when(mockDatabase.rawQuery(
        'SELECT COUNT(*) as count FROM chat_history WHERE roomId = ?',
        ['EMPTY'],
      )).thenAnswer((_) async => [{'count': 0}]);

      final result = await chatHistoryDao.getMessageCountByRoom('EMPTY');

      expect(result, 0);
    });

    test('getMessageCountByRoom handles null gracefully', () async {
      when(mockDatabase.rawQuery(
        'SELECT COUNT(*) as count FROM chat_history WHERE roomId = ?',
        ['ROOM'],
      )).thenAnswer((_) async => [{'count': null}]);

      final result = await chatHistoryDao.getMessageCountByRoom('ROOM');

      expect(result, 0);
    });
  });

  group('ChatHistoryDao - Edge Cases', () {
    test('handles long message content', () async {
      final longMessage = 'A' * 50000; // 50KB message
      final message = ChatHistoryModel(
        roomId: 'ROOM',
        roomName: 'Room',
        senderName: 'User',
        message: longMessage,
        messageType: 'text',
        isOwnMessage: true,
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('chat_history', message.toMap()))
          .thenAnswer((_) async => 1);

      final result = await chatHistoryDao.insert(message);

      expect(result, 1);
    });

    test('handles special characters in content', () async {
      final message = ChatHistoryModel(
        roomId: 'ROOM',
        roomName: 'Test\'s "Room" & <More>',
        senderName: 'O\'Brien',
        message: 'Line1\nLine2\tTab\r\nNewLine',
        messageType: 'text',
        isOwnMessage: true,
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('chat_history', message.toMap()))
          .thenAnswer((_) async => 1);

      final result = await chatHistoryDao.insert(message);

      expect(result, 1);
    });

    test('handles emoji in content', () async {
      final message = ChatHistoryModel(
        roomId: 'ROOM',
        roomName: 'Room',
        senderName: 'User',
        message: '🎉 Hello! 🌍 Welcome 👋',
        messageType: 'text',
        isOwnMessage: true,
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('chat_history', message.toMap()))
          .thenAnswer((_) async => 1);

      final result = await chatHistoryDao.insert(message);

      expect(result, 1);
    });

    test('handles unicode in room name and sender', () async {
      final message = ChatHistoryModel(
        roomId: 'ROOM_JP',
        roomName: '緊急連絡室',
        senderName: '田中太郎',
        message: 'こんにちは',
        messageType: 'text',
        isOwnMessage: false,
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('chat_history', message.toMap()))
          .thenAnswer((_) async => 1);

      final result = await chatHistoryDao.insert(message);

      expect(result, 1);
    });
  });
}
