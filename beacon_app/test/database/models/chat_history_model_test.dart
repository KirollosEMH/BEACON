import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/database/models/chat_history_model.dart';

void main() {
  group('ChatHistoryModel', () {
    final testDateTime = DateTime(2025, 12, 20, 10, 30, 0);

    group('Constructor', () {
      test('creates ChatHistoryModel with required fields', () {
        final chat = ChatHistoryModel(
          roomId: 'room-123',
          roomName: 'Emergency Room',
          senderName: 'John Doe',
          message: 'Hello everyone',
          messageType: 'text',
          isOwnMessage: true,
          timestamp: testDateTime,
        );

        expect(chat.roomId, 'room-123');
        expect(chat.roomName, 'Emergency Room');
        expect(chat.senderName, 'John Doe');
        expect(chat.message, 'Hello everyone');
        expect(chat.messageType, 'text');
        expect(chat.isOwnMessage, true);
        expect(chat.timestamp, testDateTime);
        expect(chat.synced, false);
        expect(chat.id, isNull);
        expect(chat.senderPhone, isNull);
      });

      test('creates ChatHistoryModel with all fields', () {
        final chat = ChatHistoryModel(
          id: 1,
          roomId: 'room-456',
          roomName: 'Medical Team',
          senderName: 'Jane Smith',
          senderPhone: '+1234567890',
          message: 'Need assistance!',
          messageType: 'emergency',
          isOwnMessage: false,
          timestamp: testDateTime,
          synced: true,
        );

        expect(chat.id, 1);
        expect(chat.senderPhone, '+1234567890');
        expect(chat.messageType, 'emergency');
        expect(chat.isOwnMessage, false);
        expect(chat.synced, true);
      });
    });

    group('toMap', () {
      test('converts ChatHistoryModel to Map correctly', () {
        final chat = ChatHistoryModel(
          id: 1,
          roomId: 'room-123',
          roomName: 'Test Room',
          senderName: 'Test User',
          senderPhone: '+9999999999',
          message: 'Test message',
          messageType: 'text',
          isOwnMessage: true,
          timestamp: testDateTime,
          synced: false,
        );

        final map = chat.toMap();

        expect(map['id'], 1);
        expect(map['roomId'], 'room-123');
        expect(map['roomName'], 'Test Room');
        expect(map['senderName'], 'Test User');
        expect(map['senderPhone'], '+9999999999');
        expect(map['message'], 'Test message');
        expect(map['messageType'], 'text');
        expect(map['isOwnMessage'], 1); // boolean stored as int
        expect(map['timestamp'], testDateTime.toIso8601String());
        expect(map['synced'], 0); // boolean stored as int
      });

      test('converts boolean fields to integers', () {
        final chatOwn = ChatHistoryModel(
          roomId: 'room-1',
          roomName: 'Room 1',
          senderName: 'User',
          message: 'Test',
          messageType: 'text',
          isOwnMessage: true,
          timestamp: testDateTime,
          synced: true,
        );

        final chatOther = ChatHistoryModel(
          roomId: 'room-2',
          roomName: 'Room 2',
          senderName: 'Other',
          message: 'Test',
          messageType: 'text',
          isOwnMessage: false,
          timestamp: testDateTime,
          synced: false,
        );

        expect(chatOwn.toMap()['isOwnMessage'], 1);
        expect(chatOwn.toMap()['synced'], 1);
        expect(chatOther.toMap()['isOwnMessage'], 0);
        expect(chatOther.toMap()['synced'], 0);
      });
    });

    group('fromMap', () {
      test('creates ChatHistoryModel from Map correctly', () {
        final map = {
          'id': 1,
          'roomId': 'room-123',
          'roomName': 'Test Room',
          'senderName': 'Test User',
          'senderPhone': '+1234567890',
          'message': 'Test message',
          'messageType': 'text',
          'isOwnMessage': 1,
          'timestamp': '2025-12-20T10:30:00.000',
          'synced': 0,
        };

        final chat = ChatHistoryModel.fromMap(map);

        expect(chat.id, 1);
        expect(chat.roomId, 'room-123');
        expect(chat.roomName, 'Test Room');
        expect(chat.senderName, 'Test User');
        expect(chat.senderPhone, '+1234567890');
        expect(chat.message, 'Test message');
        expect(chat.messageType, 'text');
        expect(chat.isOwnMessage, true);
        expect(chat.synced, false);
      });

      test('handles integer boolean conversion from Map', () {
        final map1 = {
          'id': 1,
          'roomId': 'room-1',
          'roomName': 'Room',
          'senderName': 'User',
          'senderPhone': null,
          'message': 'Test',
          'messageType': 'text',
          'isOwnMessage': 1,
          'timestamp': '2025-12-20T10:30:00.000',
          'synced': 1,
        };

        final map0 = {
          'id': 2,
          'roomId': 'room-2',
          'roomName': 'Room',
          'senderName': 'User',
          'senderPhone': null,
          'message': 'Test',
          'messageType': 'text',
          'isOwnMessage': 0,
          'timestamp': '2025-12-20T10:30:00.000',
          'synced': 0,
        };

        final chat1 = ChatHistoryModel.fromMap(map1);
        final chat0 = ChatHistoryModel.fromMap(map0);

        expect(chat1.isOwnMessage, true);
        expect(chat1.synced, true);
        expect(chat0.isOwnMessage, false);
        expect(chat0.synced, false);
      });

      test('parses timestamp string to DateTime', () {
        final map = {
          'id': 1,
          'roomId': 'room-123',
          'roomName': 'Room',
          'senderName': 'User',
          'senderPhone': null,
          'message': 'Test',
          'messageType': 'text',
          'isOwnMessage': 1,
          'timestamp': '2025-12-20T15:45:30.000',
          'synced': 0,
        };

        final chat = ChatHistoryModel.fromMap(map);

        expect(chat.timestamp.year, 2025);
        expect(chat.timestamp.month, 12);
        expect(chat.timestamp.day, 20);
        expect(chat.timestamp.hour, 15);
        expect(chat.timestamp.minute, 45);
        expect(chat.timestamp.second, 30);
      });
    });

    group('copyWith', () {
      test('creates copy with updated message', () {
        final original = ChatHistoryModel(
          id: 1,
          roomId: 'room-123',
          roomName: 'Test Room',
          senderName: 'User',
          message: 'Original message',
          messageType: 'text',
          isOwnMessage: true,
          timestamp: testDateTime,
        );

        final updated = original.copyWith(message: 'Updated message');

        expect(updated.message, 'Updated message');
        expect(updated.id, original.id);
        expect(updated.roomId, original.roomId);
        expect(updated.senderName, original.senderName);
      });

      test('creates copy with updated synced status', () {
        final original = ChatHistoryModel(
          roomId: 'room-123',
          roomName: 'Room',
          senderName: 'User',
          message: 'Test',
          messageType: 'text',
          isOwnMessage: true,
          timestamp: testDateTime,
          synced: false,
        );

        final updated = original.copyWith(synced: true);

        expect(updated.synced, true);
        expect(updated.message, original.message);
      });

      test('creates identical copy when no parameters provided', () {
        final original = ChatHistoryModel(
          id: 1,
          roomId: 'room-123',
          roomName: 'Room',
          senderName: 'User',
          senderPhone: '+1234567890',
          message: 'Test',
          messageType: 'text',
          isOwnMessage: true,
          timestamp: testDateTime,
          synced: false,
        );

        final copy = original.copyWith();

        expect(copy.id, original.id);
        expect(copy.roomId, original.roomId);
        expect(copy.roomName, original.roomName);
        expect(copy.senderName, original.senderName);
        expect(copy.senderPhone, original.senderPhone);
        expect(copy.message, original.message);
        expect(copy.messageType, original.messageType);
        expect(copy.isOwnMessage, original.isOwnMessage);
        expect(copy.timestamp, original.timestamp);
        expect(copy.synced, original.synced);
      });
    });

    group('Message types', () {
      test('supports text message type', () {
        final chat = ChatHistoryModel(
          roomId: 'room-1',
          roomName: 'Room',
          senderName: 'User',
          message: 'Regular text',
          messageType: 'text',
          isOwnMessage: true,
          timestamp: testDateTime,
        );

        expect(chat.messageType, 'text');
      });

      test('supports emergency message type', () {
        final chat = ChatHistoryModel(
          roomId: 'room-1',
          roomName: 'Room',
          senderName: 'User',
          message: 'EMERGENCY!',
          messageType: 'emergency',
          isOwnMessage: true,
          timestamp: testDateTime,
        );

        expect(chat.messageType, 'emergency');
      });

      test('supports system message type', () {
        final chat = ChatHistoryModel(
          roomId: 'room-1',
          roomName: 'Room',
          senderName: 'System',
          message: 'User joined the room',
          messageType: 'system',
          isOwnMessage: false,
          timestamp: testDateTime,
        );

        expect(chat.messageType, 'system');
      });
    });

    group('Round trip (toMap -> fromMap)', () {
      test('preserves all data through serialization', () {
        final original = ChatHistoryModel(
          id: 42,
          roomId: 'room-xyz',
          roomName: 'Emergency Response Team',
          senderName: 'Commander',
          senderPhone: '+1112223333',
          message: 'All units respond',
          messageType: 'emergency',
          isOwnMessage: false,
          timestamp: testDateTime,
          synced: true,
        );

        final map = original.toMap();
        final restored = ChatHistoryModel.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.roomId, original.roomId);
        expect(restored.roomName, original.roomName);
        expect(restored.senderName, original.senderName);
        expect(restored.senderPhone, original.senderPhone);
        expect(restored.message, original.message);
        expect(restored.messageType, original.messageType);
        expect(restored.isOwnMessage, original.isOwnMessage);
        expect(restored.timestamp.toIso8601String(), original.timestamp.toIso8601String());
        expect(restored.synced, original.synced);
      });
    });
  });
}
