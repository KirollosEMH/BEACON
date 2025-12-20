import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:beacon_app/database/models/saved_resource_model.dart';

// Generate mocks for Database
@GenerateMocks([Database])
import 'saved_resource_dao_test.mocks.dart';

/// A testable version of SavedResourceDao that accepts a mock database
class TestableSavedResourceDao {
  final Database _db;

  TestableSavedResourceDao(this._db);

  Future<int> insert(SavedResourceModel resource) async {
    return await _db.insert('saved_resources', resource.toMap());
  }

  Future<List<SavedResourceModel>> getAll() async {
    final maps = await _db.query('saved_resources', orderBy: 'timestamp DESC');
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  Future<SavedResourceModel?> getById(int id) async {
    final maps = await _db.query(
      'saved_resources',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return SavedResourceModel.fromMap(maps.first);
  }

  Future<List<SavedResourceModel>> getByType(String type) async {
    final maps = await _db.query(
      'saved_resources',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  Future<List<SavedResourceModel>> getByRoom(String roomId) async {
    final maps = await _db.query(
      'saved_resources',
      where: 'roomId = ?',
      whereArgs: [roomId],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  Future<List<SavedResourceModel>> getByStatus(String status) async {
    final maps = await _db.query(
      'saved_resources',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  Future<List<SavedResourceModel>> getByUrgency(String urgency) async {
    final maps = await _db.query(
      'saved_resources',
      where: 'urgency = ?',
      whereArgs: [urgency],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  Future<int> update(SavedResourceModel resource) async {
    return await _db.update(
      'saved_resources',
      resource.toMap(),
      where: 'id = ?',
      whereArgs: [resource.id],
    );
  }

  Future<int> updateStatus(int id, String status) async {
    return await _db.update(
      'saved_resources',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    return await _db.delete(
      'saved_resources',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAll() async {
    return await _db.delete('saved_resources');
  }
}

void main() {
  late MockDatabase mockDatabase;
  late TestableSavedResourceDao resourceDao;

  setUp(() {
    mockDatabase = MockDatabase();
    resourceDao = TestableSavedResourceDao(mockDatabase);
  });

  group('SavedResourceDao - Insert Operations', () {
    test('insert inserts resource and returns id', () async {
      final resource = SavedResourceModel(
        roomId: 'ROOM123',
        type: 'offer',
        category: 'Medical',
        item: 'First Aid Kit',
        quantity: 10,
        description: 'Basic supplies',
        urgency: 'High',
        ownerName: 'John Doe',
        ownerPhone: '+1234567890',
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('saved_resources', resource.toMap()))
          .thenAnswer((_) async => 1);

      final result = await resourceDao.insert(resource);

      expect(result, 1);
      verify(mockDatabase.insert('saved_resources', resource.toMap())).called(1);
    });

    test('insert handles different resource types', () async {
      final offer = SavedResourceModel(
        type: 'offer',
        category: 'Food',
        item: 'Water Bottles',
        quantity: 50,
        ownerName: 'User1',
        timestamp: DateTime.now(),
      );

      final request = SavedResourceModel(
        type: 'request',
        category: 'Shelter',
        item: 'Tent',
        quantity: 2,
        ownerName: 'User2',
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('saved_resources', any))
          .thenAnswer((_) async => 1);

      expect(await resourceDao.insert(offer), 1);
      expect(await resourceDao.insert(request), 1);
    });

    test('insert handles database error', () async {
      final resource = SavedResourceModel(
        type: 'offer',
        category: 'Medical',
        item: 'Item',
        quantity: 1,
        ownerName: 'User',
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('saved_resources', resource.toMap()))
          .thenThrow(Exception('Database error'));

      expect(
        () => resourceDao.insert(resource),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('SavedResourceDao - Query Operations', () {
    test('getAll returns all resources', () async {
      final now = DateTime.now();
      final resourceMaps = [
        {
          'id': 1,
          'roomId': 'ROOM1',
          'type': 'offer',
          'category': 'Medical',
          'item': 'First Aid',
          'quantity': 5,
          'description': null,
          'urgency': 'High',
          'ownerName': 'User1',
          'ownerPhone': null,
          'status': 'active',
          'timestamp': now.toIso8601String(),
        },
        {
          'id': 2,
          'roomId': 'ROOM2',
          'type': 'request',
          'category': 'Food',
          'item': 'Water',
          'quantity': 20,
          'description': null,
          'urgency': 'Critical',
          'ownerName': 'User2',
          'ownerPhone': null,
          'status': 'active',
          'timestamp': now.subtract(const Duration(hours: 1)).toIso8601String(),
        },
      ];

      when(mockDatabase.query('saved_resources', orderBy: 'timestamp DESC'))
          .thenAnswer((_) async => resourceMaps);

      final result = await resourceDao.getAll();

      expect(result.length, 2);
      expect(result[0].item, 'First Aid');
    });

    test('getById returns resource when found', () async {
      final now = DateTime.now();
      final resourceMap = {
        'id': 1,
        'roomId': 'ROOM123',
        'type': 'offer',
        'category': 'Medical',
        'item': 'Medicine',
        'quantity': 10,
        'description': 'Description',
        'urgency': 'High',
        'ownerName': 'User',
        'ownerPhone': '+123',
        'status': 'active',
        'timestamp': now.toIso8601String(),
      };

      when(mockDatabase.query(
        'saved_resources',
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      )).thenAnswer((_) async => [resourceMap]);

      final result = await resourceDao.getById(1);

      expect(result, isNotNull);
      expect(result!.item, 'Medicine');
    });

    test('getById returns null when not found', () async {
      when(mockDatabase.query(
        'saved_resources',
        where: 'id = ?',
        whereArgs: [999],
        limit: 1,
      )).thenAnswer((_) async => []);

      final result = await resourceDao.getById(999);

      expect(result, isNull);
    });

    test('getByType filters by resource type', () async {
      final now = DateTime.now();
      final offerMaps = [
        {
          'id': 1,
          'roomId': null,
          'type': 'offer',
          'category': 'Medical',
          'item': 'Offer Item',
          'quantity': 5,
          'description': null,
          'urgency': null,
          'ownerName': 'User',
          'ownerPhone': null,
          'status': 'active',
          'timestamp': now.toIso8601String(),
        },
      ];

      when(mockDatabase.query(
        'saved_resources',
        where: 'type = ?',
        whereArgs: ['offer'],
        orderBy: 'timestamp DESC',
      )).thenAnswer((_) async => offerMaps);

      final result = await resourceDao.getByType('offer');

      expect(result.length, 1);
      expect(result[0].type, 'offer');
    });

    test('getByRoom filters by room ID', () async {
      final now = DateTime.now();
      final roomResourceMaps = [
        {
          'id': 1,
          'roomId': 'ROOM123',
          'type': 'offer',
          'category': 'Food',
          'item': 'Food Item',
          'quantity': 10,
          'description': null,
          'urgency': null,
          'ownerName': 'User',
          'ownerPhone': null,
          'status': 'active',
          'timestamp': now.toIso8601String(),
        },
      ];

      when(mockDatabase.query(
        'saved_resources',
        where: 'roomId = ?',
        whereArgs: ['ROOM123'],
        orderBy: 'timestamp DESC',
      )).thenAnswer((_) async => roomResourceMaps);

      final result = await resourceDao.getByRoom('ROOM123');

      expect(result.length, 1);
      expect(result[0].roomId, 'ROOM123');
    });

    test('getByStatus filters by status', () async {
      final now = DateTime.now();
      final activeMaps = [
        {
          'id': 1,
          'roomId': null,
          'type': 'offer',
          'category': 'Shelter',
          'item': 'Tent',
          'quantity': 3,
          'description': null,
          'urgency': null,
          'ownerName': 'User',
          'ownerPhone': null,
          'status': 'active',
          'timestamp': now.toIso8601String(),
        },
      ];

      when(mockDatabase.query(
        'saved_resources',
        where: 'status = ?',
        whereArgs: ['active'],
        orderBy: 'timestamp DESC',
      )).thenAnswer((_) async => activeMaps);

      final result = await resourceDao.getByStatus('active');

      expect(result.length, 1);
      expect(result[0].status, 'active');
    });

    test('getByUrgency filters by urgency', () async {
      final now = DateTime.now();
      final highUrgencyMaps = [
        {
          'id': 1,
          'roomId': null,
          'type': 'request',
          'category': 'Medical',
          'item': 'Urgent Medical',
          'quantity': 1,
          'description': null,
          'urgency': 'Critical',
          'ownerName': 'User',
          'ownerPhone': null,
          'status': 'active',
          'timestamp': now.toIso8601String(),
        },
      ];

      when(mockDatabase.query(
        'saved_resources',
        where: 'urgency = ?',
        whereArgs: ['Critical'],
        orderBy: 'timestamp DESC',
      )).thenAnswer((_) async => highUrgencyMaps);

      final result = await resourceDao.getByUrgency('Critical');

      expect(result.length, 1);
      expect(result[0].urgency, 'Critical');
    });
  });

  group('SavedResourceDao - Update Operations', () {
    test('update updates resource record', () async {
      final resource = SavedResourceModel(
        id: 1,
        type: 'offer',
        category: 'Medical',
        item: 'Updated Item',
        quantity: 20,
        ownerName: 'User',
        timestamp: DateTime.now(),
      );

      when(mockDatabase.update(
        'saved_resources',
        resource.toMap(),
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await resourceDao.update(resource);

      expect(result, 1);
    });

    test('updateStatus updates resource status', () async {
      when(mockDatabase.update(
        'saved_resources',
        {'status': 'fulfilled'},
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await resourceDao.updateStatus(1, 'fulfilled');

      expect(result, 1);
    });

    test('updateStatus returns 0 for non-existent resource', () async {
      when(mockDatabase.update(
        'saved_resources',
        {'status': 'fulfilled'},
        where: 'id = ?',
        whereArgs: [999],
      )).thenAnswer((_) async => 0);

      final result = await resourceDao.updateStatus(999, 'fulfilled');

      expect(result, 0);
    });
  });

  group('SavedResourceDao - Delete Operations', () {
    test('delete removes resource', () async {
      when(mockDatabase.delete(
        'saved_resources',
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await resourceDao.delete(1);

      expect(result, 1);
    });

    test('delete returns 0 for non-existent resource', () async {
      when(mockDatabase.delete(
        'saved_resources',
        where: 'id = ?',
        whereArgs: [999],
      )).thenAnswer((_) async => 0);

      final result = await resourceDao.delete(999);

      expect(result, 0);
    });

    test('deleteAll removes all resources', () async {
      when(mockDatabase.delete('saved_resources'))
          .thenAnswer((_) async => 30);

      final result = await resourceDao.deleteAll();

      expect(result, 30);
    });
  });

  group('SavedResourceDao - Edge Cases', () {
    test('handles special characters in item name', () async {
      final resource = SavedResourceModel(
        type: 'offer',
        category: 'Medical',
        item: "John's \"Special\" Medicine & <More>",
        quantity: 5,
        ownerName: "O'Brien",
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('saved_resources', resource.toMap()))
          .thenAnswer((_) async => 1);

      final result = await resourceDao.insert(resource);

      expect(result, 1);
    });

    test('handles unicode in item name', () async {
      final resource = SavedResourceModel(
        type: 'offer',
        category: 'Medical',
        item: '医療物資 🏥',
        quantity: 10,
        ownerName: '田中太郎',
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('saved_resources', resource.toMap()))
          .thenAnswer((_) async => 1);

      final result = await resourceDao.insert(resource);

      expect(result, 1);
    });

    test('handles different urgency levels', () async {
      for (final urgency in ['Low', 'Medium', 'High', 'Critical']) {
        final resource = SavedResourceModel(
          type: 'request',
          category: 'Medical',
          item: 'Test Item',
          quantity: 1,
          urgency: urgency,
          ownerName: 'User',
          timestamp: DateTime.now(),
        );

        when(mockDatabase.insert('saved_resources', resource.toMap()))
            .thenAnswer((_) async => 1);

        final result = await resourceDao.insert(resource);

        expect(result, 1);
      }
    });

    test('handles different status values', () async {
      for (final status in ['active', 'fulfilled', 'expired']) {
        final resource = SavedResourceModel(
          type: 'offer',
          category: 'Food',
          item: 'Test Item',
          quantity: 1,
          ownerName: 'User',
          status: status,
          timestamp: DateTime.now(),
        );

        when(mockDatabase.insert('saved_resources', resource.toMap()))
            .thenAnswer((_) async => 1);

        final result = await resourceDao.insert(resource);

        expect(result, 1);
      }
    });
  });
}
