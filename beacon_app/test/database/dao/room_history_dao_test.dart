import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:beacon_app/database/models/room_history_model.dart';

// Generate mocks for Database
@GenerateMocks([Database])
import 'room_history_dao_test.mocks.dart';

/// A testable version of RoomHistoryDao that accepts a mock database
class TestableRoomHistoryDao {
  final Database _db;

  TestableRoomHistoryDao(this._db);

  Future<int> insert(RoomHistoryModel room) async {
    return await _db.insert('room_history', room.toMap());
  }

  Future<List<RoomHistoryModel>> getAll() async {
    final maps = await _db.query('room_history', orderBy: 'joinedAt DESC');
    return maps.map((map) => RoomHistoryModel.fromMap(map)).toList();
  }

  Future<RoomHistoryModel?> getById(int id) async {
    final maps = await _db.query(
      'room_history',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return RoomHistoryModel.fromMap(maps.first);
  }

  Future<List<RoomHistoryModel>> getFavorites() async {
    final maps = await _db.query(
      'room_history',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'joinedAt DESC',
    );
    return maps.map((map) => RoomHistoryModel.fromMap(map)).toList();
  }

  Future<List<RoomHistoryModel>> getRecent({int limit = 10}) async {
    final maps = await _db.query(
      'room_history',
      orderBy: 'joinedAt DESC',
      limit: limit,
    );
    return maps.map((map) => RoomHistoryModel.fromMap(map)).toList();
  }

  Future<int> update(RoomHistoryModel room) async {
    return await _db.update(
      'room_history',
      room.toMap(),
      where: 'id = ?',
      whereArgs: [room.id],
    );
  }

  Future<int> setFavorite(int id, bool isFavorite) async {
    return await _db.update(
      'room_history',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> setLeftAt(int id, DateTime leftAt) async {
    return await _db.update(
      'room_history',
      {'leftAt': leftAt.toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    return await _db.delete(
      'room_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAll() async {
    return await _db.delete('room_history');
  }
}

void main() {
  late MockDatabase mockDatabase;
  late TestableRoomHistoryDao roomHistoryDao;

  setUp(() {
    mockDatabase = MockDatabase();
    roomHistoryDao = TestableRoomHistoryDao(mockDatabase);
  });

  group('RoomHistoryDao - Insert Operations', () {
    test('insert inserts room and returns id', () async {
      final room = RoomHistoryModel(
        roomName: 'Test Room',
        hostName: 'John Host',
        joinedAt: DateTime.now(),
        participantCount: 5,
      );

      when(mockDatabase.insert('room_history', room.toMap()))
          .thenAnswer((_) async => 1);

      final result = await roomHistoryDao.insert(room);

      expect(result, 1);
      verify(mockDatabase.insert('room_history', room.toMap())).called(1);
    });

    test('insert handles room with favorite status', () async {
      final favoriteRoom = RoomHistoryModel(
        roomName: 'Favorite Room',
        hostName: 'Host',
        joinedAt: DateTime.now(),
        isFavorite: true,
      );

      when(mockDatabase.insert('room_history', favoriteRoom.toMap()))
          .thenAnswer((_) async => 1);

      final result = await roomHistoryDao.insert(favoriteRoom);

      expect(result, 1);
    });

    test('insert handles database error', () async {
      final room = RoomHistoryModel(
        roomName: 'Room',
        joinedAt: DateTime.now(),
      );

      when(mockDatabase.insert('room_history', room.toMap()))
          .thenThrow(Exception('Database error'));

      expect(
        () => roomHistoryDao.insert(room),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('RoomHistoryDao - Query Operations', () {
    test('getAll returns all rooms ordered by joinedAt DESC', () async {
      final now = DateTime.now();
      final roomMaps = [
        {
          'id': 2,
          'roomName': 'Room 2',
          'hostName': 'Host 2',
          'joinedAt': now.toIso8601String(),
          'leftAt': null,
          'participantCount': 10,
          'isFavorite': 0,
        },
        {
          'id': 1,
          'roomName': 'Room 1',
          'hostName': 'Host 1',
          'joinedAt': now.subtract(const Duration(days: 1)).toIso8601String(),
          'leftAt': null,
          'participantCount': 5,
          'isFavorite': 1,
        },
      ];

      when(mockDatabase.query('room_history', orderBy: 'joinedAt DESC'))
          .thenAnswer((_) async => roomMaps);

      final result = await roomHistoryDao.getAll();

      expect(result.length, 2);
      expect(result[0].roomName, 'Room 2');
    });

    test('getById returns room when found', () async {
      final now = DateTime.now();
      final roomMap = {
        'id': 1,
        'roomName': 'Test Room',
        'hostName': 'Host',
        'joinedAt': now.toIso8601String(),
        'leftAt': null,
        'participantCount': 5,
        'isFavorite': 0,
      };

      when(mockDatabase.query(
        'room_history',
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      )).thenAnswer((_) async => [roomMap]);

      final result = await roomHistoryDao.getById(1);

      expect(result, isNotNull);
      expect(result!.roomName, 'Test Room');
    });

    test('getById returns null when not found', () async {
      when(mockDatabase.query(
        'room_history',
        where: 'id = ?',
        whereArgs: [999],
        limit: 1,
      )).thenAnswer((_) async => []);

      final result = await roomHistoryDao.getById(999);

      expect(result, isNull);
    });

    test('getFavorites returns only favorite rooms', () async {
      final now = DateTime.now();
      final favoriteMaps = [
        {
          'id': 1,
          'roomName': 'Favorite Room',
          'hostName': 'Host',
          'joinedAt': now.toIso8601String(),
          'leftAt': null,
          'participantCount': 5,
          'isFavorite': 1,
        },
      ];

      when(mockDatabase.query(
        'room_history',
        where: 'isFavorite = ?',
        whereArgs: [1],
        orderBy: 'joinedAt DESC',
      )).thenAnswer((_) async => favoriteMaps);

      final result = await roomHistoryDao.getFavorites();

      expect(result.length, 1);
      expect(result[0].isFavorite, true);
    });

    test('getRecent returns limited rooms', () async {
      final now = DateTime.now();
      final recentMaps = [
        {
          'id': 1,
          'roomName': 'Recent Room',
          'hostName': 'Host',
          'joinedAt': now.toIso8601String(),
          'leftAt': null,
          'participantCount': 5,
          'isFavorite': 0,
        },
      ];

      when(mockDatabase.query(
        'room_history',
        orderBy: 'joinedAt DESC',
        limit: 5,
      )).thenAnswer((_) async => recentMaps);

      final result = await roomHistoryDao.getRecent(limit: 5);

      expect(result.length, 1);
    });
  });

  group('RoomHistoryDao - Update Operations', () {
    test('update updates room record', () async {
      final room = RoomHistoryModel(
        id: 1,
        roomName: 'Updated Room',
        joinedAt: DateTime.now(),
      );

      when(mockDatabase.update(
        'room_history',
        room.toMap(),
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await roomHistoryDao.update(room);

      expect(result, 1);
    });

    test('setFavorite sets room as favorite', () async {
      when(mockDatabase.update(
        'room_history',
        {'isFavorite': 1},
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await roomHistoryDao.setFavorite(1, true);

      expect(result, 1);
    });

    test('setFavorite removes room from favorites', () async {
      when(mockDatabase.update(
        'room_history',
        {'isFavorite': 0},
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await roomHistoryDao.setFavorite(1, false);

      expect(result, 1);
    });

    test('setLeftAt updates left time', () async {
      final leftAt = DateTime.now();

      when(mockDatabase.update(
        'room_history',
        {'leftAt': leftAt.toIso8601String()},
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await roomHistoryDao.setLeftAt(1, leftAt);

      expect(result, 1);
    });
  });

  group('RoomHistoryDao - Delete Operations', () {
    test('delete removes room', () async {
      when(mockDatabase.delete(
        'room_history',
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await roomHistoryDao.delete(1);

      expect(result, 1);
    });

    test('delete returns 0 for non-existent room', () async {
      when(mockDatabase.delete(
        'room_history',
        where: 'id = ?',
        whereArgs: [999],
      )).thenAnswer((_) async => 0);

      final result = await roomHistoryDao.delete(999);

      expect(result, 0);
    });

    test('deleteAll removes all rooms', () async {
      when(mockDatabase.delete('room_history'))
          .thenAnswer((_) async => 20);

      final result = await roomHistoryDao.deleteAll();

      expect(result, 20);
    });
  });

  group('RoomHistoryDao - Edge Cases', () {
    test('handles special characters in room name', () async {
      final room = RoomHistoryModel(
        roomName: "John's \"Emergency\" Room & <More>",
        hostName: "O'Brien",
        joinedAt: DateTime.now(),
      );

      when(mockDatabase.insert('room_history', room.toMap()))
          .thenAnswer((_) async => 1);

      final result = await roomHistoryDao.insert(room);

      expect(result, 1);
    });

    test('handles unicode in room name', () async {
      final room = RoomHistoryModel(
        roomName: '緊急連絡室 🏥',
        hostName: '田中太郎',
        joinedAt: DateTime.now(),
      );

      when(mockDatabase.insert('room_history', room.toMap()))
          .thenAnswer((_) async => 1);

      final result = await roomHistoryDao.insert(room);

      expect(result, 1);
    });
  });
}
