import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/database/models/room_history_model.dart';

void main() {
  group('RoomHistoryModel', () {
    final testJoinedAt = DateTime(2025, 12, 20, 10, 0, 0);
    final testLeftAt = DateTime(2025, 12, 20, 12, 30, 0);

    group('Constructor', () {
      test('creates RoomHistoryModel with required fields', () {
        final room = RoomHistoryModel(
          roomName: 'Emergency Response',
          joinedAt: testJoinedAt,
        );

        expect(room.roomName, 'Emergency Response');
        expect(room.joinedAt, testJoinedAt);
        expect(room.isFavorite, false);
        expect(room.id, isNull);
        expect(room.hostName, isNull);
        expect(room.leftAt, isNull);
        expect(room.participantCount, isNull);
      });

      test('creates RoomHistoryModel with all fields', () {
        final room = RoomHistoryModel(
          id: 1,
          roomName: 'Medical Team',
          hostName: 'Dr. Smith',
          joinedAt: testJoinedAt,
          leftAt: testLeftAt,
          participantCount: 15,
          isFavorite: true,
        );

        expect(room.id, 1);
        expect(room.roomName, 'Medical Team');
        expect(room.hostName, 'Dr. Smith');
        expect(room.joinedAt, testJoinedAt);
        expect(room.leftAt, testLeftAt);
        expect(room.participantCount, 15);
        expect(room.isFavorite, true);
      });
    });

    group('toMap', () {
      test('converts RoomHistoryModel to Map correctly', () {
        final room = RoomHistoryModel(
          id: 1,
          roomName: 'Test Room',
          hostName: 'Host User',
          joinedAt: testJoinedAt,
          leftAt: testLeftAt,
          participantCount: 10,
          isFavorite: true,
        );

        final map = room.toMap();

        expect(map['id'], 1);
        expect(map['roomName'], 'Test Room');
        expect(map['hostName'], 'Host User');
        expect(map['joinedAt'], testJoinedAt.toIso8601String());
        expect(map['leftAt'], testLeftAt.toIso8601String());
        expect(map['participantCount'], 10);
        expect(map['isFavorite'], 1); // boolean to int
      });

      test('converts isFavorite boolean to integer', () {
        final favoriteRoom = RoomHistoryModel(
          roomName: 'Favorite',
          joinedAt: testJoinedAt,
          isFavorite: true,
        );

        final regularRoom = RoomHistoryModel(
          roomName: 'Regular',
          joinedAt: testJoinedAt,
          isFavorite: false,
        );

        expect(favoriteRoom.toMap()['isFavorite'], 1);
        expect(regularRoom.toMap()['isFavorite'], 0);
      });

      test('handles null leftAt', () {
        final room = RoomHistoryModel(
          roomName: 'Active Room',
          joinedAt: testJoinedAt,
        );

        final map = room.toMap();

        expect(map['leftAt'], isNull);
      });
    });

    group('fromMap', () {
      test('creates RoomHistoryModel from Map correctly', () {
        final map = {
          'id': 1,
          'roomName': 'Test Room',
          'hostName': 'Test Host',
          'joinedAt': '2025-12-20T10:00:00.000',
          'leftAt': '2025-12-20T12:30:00.000',
          'participantCount': 20,
          'isFavorite': 1,
        };

        final room = RoomHistoryModel.fromMap(map);

        expect(room.id, 1);
        expect(room.roomName, 'Test Room');
        expect(room.hostName, 'Test Host');
        expect(room.joinedAt.year, 2025);
        expect(room.joinedAt.month, 12);
        expect(room.joinedAt.day, 20);
        expect(room.leftAt?.hour, 12);
        expect(room.leftAt?.minute, 30);
        expect(room.participantCount, 20);
        expect(room.isFavorite, true);
      });

      test('handles integer boolean conversion for isFavorite', () {
        final map1 = {
          'id': 1,
          'roomName': 'Room 1',
          'hostName': null,
          'joinedAt': '2025-12-20T10:00:00.000',
          'leftAt': null,
          'participantCount': null,
          'isFavorite': 1,
        };

        final map0 = {
          'id': 2,
          'roomName': 'Room 2',
          'hostName': null,
          'joinedAt': '2025-12-20T10:00:00.000',
          'leftAt': null,
          'participantCount': null,
          'isFavorite': 0,
        };

        final mapNull = {
          'id': 3,
          'roomName': 'Room 3',
          'hostName': null,
          'joinedAt': '2025-12-20T10:00:00.000',
          'leftAt': null,
          'participantCount': null,
          'isFavorite': null,
        };

        expect(RoomHistoryModel.fromMap(map1).isFavorite, true);
        expect(RoomHistoryModel.fromMap(map0).isFavorite, false);
        expect(RoomHistoryModel.fromMap(mapNull).isFavorite, false);
      });

      test('handles null leftAt from Map', () {
        final map = {
          'id': 1,
          'roomName': 'Active Room',
          'hostName': 'Host',
          'joinedAt': '2025-12-20T10:00:00.000',
          'leftAt': null,
          'participantCount': 5,
          'isFavorite': 0,
        };

        final room = RoomHistoryModel.fromMap(map);

        expect(room.leftAt, isNull);
      });
    });

    group('copyWith', () {
      test('creates copy with updated roomName', () {
        final original = RoomHistoryModel(
          id: 1,
          roomName: 'Original Name',
          joinedAt: testJoinedAt,
        );

        final updated = original.copyWith(roomName: 'Updated Name');

        expect(updated.roomName, 'Updated Name');
        expect(updated.id, original.id);
        expect(updated.joinedAt, original.joinedAt);
      });

      test('creates copy with updated favorite status', () {
        final original = RoomHistoryModel(
          roomName: 'Room',
          joinedAt: testJoinedAt,
          isFavorite: false,
        );

        final updated = original.copyWith(isFavorite: true);

        expect(updated.isFavorite, true);
        expect(updated.roomName, original.roomName);
      });

      test('creates copy with leftAt set', () {
        final original = RoomHistoryModel(
          roomName: 'Room',
          joinedAt: testJoinedAt,
        );

        final updated = original.copyWith(leftAt: testLeftAt);

        expect(updated.leftAt, testLeftAt);
        expect(updated.joinedAt, original.joinedAt);
      });

      test('creates identical copy when no parameters provided', () {
        final original = RoomHistoryModel(
          id: 1,
          roomName: 'Room',
          hostName: 'Host',
          joinedAt: testJoinedAt,
          leftAt: testLeftAt,
          participantCount: 10,
          isFavorite: true,
        );

        final copy = original.copyWith();

        expect(copy.id, original.id);
        expect(copy.roomName, original.roomName);
        expect(copy.hostName, original.hostName);
        expect(copy.joinedAt, original.joinedAt);
        expect(copy.leftAt, original.leftAt);
        expect(copy.participantCount, original.participantCount);
        expect(copy.isFavorite, original.isFavorite);
      });
    });

    group('Round trip (toMap -> fromMap)', () {
      test('preserves all data through serialization', () {
        final original = RoomHistoryModel(
          id: 42,
          roomName: 'Disaster Response HQ',
          hostName: 'Commander',
          joinedAt: testJoinedAt,
          leftAt: testLeftAt,
          participantCount: 50,
          isFavorite: true,
        );

        final map = original.toMap();
        final restored = RoomHistoryModel.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.roomName, original.roomName);
        expect(restored.hostName, original.hostName);
        expect(restored.joinedAt.toIso8601String(), original.joinedAt.toIso8601String());
        expect(restored.leftAt?.toIso8601String(), original.leftAt?.toIso8601String());
        expect(restored.participantCount, original.participantCount);
        expect(restored.isFavorite, original.isFavorite);
      });

      test('preserves null values through serialization', () {
        final original = RoomHistoryModel(
          roomName: 'Minimal Room',
          joinedAt: testJoinedAt,
        );

        final map = original.toMap();
        final restored = RoomHistoryModel.fromMap(map);

        expect(restored.id, isNull);
        expect(restored.hostName, isNull);
        expect(restored.leftAt, isNull);
        expect(restored.participantCount, isNull);
      });
    });
  });
}
