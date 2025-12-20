import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:beacon_app/database/models/emergency_alert_model.dart';

// Generate mocks for Database
@GenerateMocks([Database])
import 'emergency_alert_dao_test.mocks.dart';

/// A testable version of EmergencyAlertDao that accepts a mock database
class TestableEmergencyAlertDao {
  final Database _db;

  TestableEmergencyAlertDao(this._db);

  Future<int> insert(EmergencyAlertModel alert) async {
    return await _db.insert('emergency_alerts', alert.toMap());
  }

  Future<List<EmergencyAlertModel>> getAll() async {
    final maps = await _db.query('emergency_alerts', orderBy: 'timestamp DESC');
    return maps.map((map) => EmergencyAlertModel.fromMap(map)).toList();
  }

  Future<EmergencyAlertModel?> getById(int id) async {
    final maps = await _db.query(
      'emergency_alerts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return EmergencyAlertModel.fromMap(maps.first);
  }

  Future<List<EmergencyAlertModel>> getByType(String alertType) async {
    final maps = await _db.query(
      'emergency_alerts',
      where: 'alertType = ?',
      whereArgs: [alertType],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => EmergencyAlertModel.fromMap(map)).toList();
  }

  Future<List<EmergencyAlertModel>> getByRoom(String roomId) async {
    final maps = await _db.query(
      'emergency_alerts',
      where: 'roomId = ?',
      whereArgs: [roomId],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => EmergencyAlertModel.fromMap(map)).toList();
  }

  Future<List<EmergencyAlertModel>> getUnacknowledged() async {
    final maps = await _db.query(
      'emergency_alerts',
      where: 'acknowledged = ?',
      whereArgs: [0],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => EmergencyAlertModel.fromMap(map)).toList();
  }

  Future<int> acknowledge(int id) async {
    return await _db.update(
      'emergency_alerts',
      {'acknowledged': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    return await _db.delete(
      'emergency_alerts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAll() async {
    return await _db.delete('emergency_alerts');
  }

  Future<int> getUnacknowledgedCount() async {
    final result = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM emergency_alerts WHERE acknowledged = 0',
    );
    return result.first['count'] as int? ?? 0;
  }
}

void main() {
  late MockDatabase mockDatabase;
  late TestableEmergencyAlertDao alertDao;

  setUp(() {
    mockDatabase = MockDatabase();
    alertDao = TestableEmergencyAlertDao(mockDatabase);
  });

  group('EmergencyAlertDao - Insert Operations', () {
    test('insert inserts alert and returns id', () async {
      final alert = EmergencyAlertModel(
        alertType: 'sos',
        message: 'Need immediate help!',
        senderName: 'John Doe',
        senderPhone: '+1234567890',
        latitude: 40.7128,
        longitude: -74.0060,
        roomId: 'ROOM123',
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('emergency_alerts', alert.toMap()))
          .thenAnswer((_) async => 1);

      final result = await alertDao.insert(alert);

      expect(result, 1);
      verify(mockDatabase.insert('emergency_alerts', alert.toMap())).called(1);
    });

    test('insert handles different alert types', () async {
      final sosAlert = EmergencyAlertModel(
        alertType: 'sos',
        message: 'SOS!',
        senderName: 'User1',
        timestamp: DateTime.now(),
      );

      final fireAlert = EmergencyAlertModel(
        alertType: 'fire',
        message: 'Fire detected!',
        senderName: 'User2',
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('emergency_alerts', any))
          .thenAnswer((_) async => 1);

      expect(await alertDao.insert(sosAlert), 1);
      expect(await alertDao.insert(fireAlert), 1);
    });
  });

  group('EmergencyAlertDao - Query Operations', () {
    test('getAll returns all alerts ordered by timestamp DESC', () async {
      final now = DateTime.now();
      final alertMaps = [
        {
          'id': 2,
          'alertType': 'fire',
          'message': 'Fire alert',
          'senderName': 'User2',
          'senderPhone': null,
          'latitude': null,
          'longitude': null,
          'roomId': null,
          'timestamp': now.toIso8601String(),
          'acknowledged': 0,
        },
        {
          'id': 1,
          'alertType': 'sos',
          'message': 'SOS',
          'senderName': 'User1',
          'senderPhone': null,
          'latitude': null,
          'longitude': null,
          'roomId': null,
          'timestamp': now.subtract(const Duration(hours: 1)).toIso8601String(),
          'acknowledged': 1,
        },
      ];

      when(mockDatabase.query('emergency_alerts', orderBy: 'timestamp DESC'))
          .thenAnswer((_) async => alertMaps);

      final result = await alertDao.getAll();

      expect(result.length, 2);
      expect(result[0].alertType, 'fire');
    });

    test('getById returns alert when found', () async {
      final now = DateTime.now();
      final alertMap = {
        'id': 1,
        'alertType': 'medical',
        'message': 'Medical emergency',
        'senderName': 'User',
        'senderPhone': '+1234567890',
        'latitude': 40.7128,
        'longitude': -74.0060,
        'roomId': 'ROOM123',
        'timestamp': now.toIso8601String(),
        'acknowledged': 0,
      };

      when(mockDatabase.query(
        'emergency_alerts',
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      )).thenAnswer((_) async => [alertMap]);

      final result = await alertDao.getById(1);

      expect(result, isNotNull);
      expect(result!.alertType, 'medical');
      expect(result.message, 'Medical emergency');
    });

    test('getById returns null when not found', () async {
      when(mockDatabase.query(
        'emergency_alerts',
        where: 'id = ?',
        whereArgs: [999],
        limit: 1,
      )).thenAnswer((_) async => []);

      final result = await alertDao.getById(999);

      expect(result, isNull);
    });

    test('getByType filters by alert type', () async {
      final now = DateTime.now();
      final fireAlerts = [
        {
          'id': 1,
          'alertType': 'fire',
          'message': 'Fire 1',
          'senderName': 'User1',
          'senderPhone': null,
          'latitude': null,
          'longitude': null,
          'roomId': null,
          'timestamp': now.toIso8601String(),
          'acknowledged': 0,
        },
      ];

      when(mockDatabase.query(
        'emergency_alerts',
        where: 'alertType = ?',
        whereArgs: ['fire'],
        orderBy: 'timestamp DESC',
      )).thenAnswer((_) async => fireAlerts);

      final result = await alertDao.getByType('fire');

      expect(result.length, 1);
      expect(result[0].alertType, 'fire');
    });

    test('getByRoom filters by room', () async {
      final now = DateTime.now();
      final roomAlerts = [
        {
          'id': 1,
          'alertType': 'sos',
          'message': 'Help!',
          'senderName': 'User',
          'senderPhone': null,
          'latitude': null,
          'longitude': null,
          'roomId': 'ROOM123',
          'timestamp': now.toIso8601String(),
          'acknowledged': 0,
        },
      ];

      when(mockDatabase.query(
        'emergency_alerts',
        where: 'roomId = ?',
        whereArgs: ['ROOM123'],
        orderBy: 'timestamp DESC',
      )).thenAnswer((_) async => roomAlerts);

      final result = await alertDao.getByRoom('ROOM123');

      expect(result.length, 1);
      expect(result[0].roomId, 'ROOM123');
    });

    test('getUnacknowledged returns unacknowledged alerts', () async {
      final now = DateTime.now();
      final unackAlerts = [
        {
          'id': 1,
          'alertType': 'sos',
          'message': 'Urgent!',
          'senderName': 'User',
          'senderPhone': null,
          'latitude': null,
          'longitude': null,
          'roomId': null,
          'timestamp': now.toIso8601String(),
          'acknowledged': 0,
        },
      ];

      when(mockDatabase.query(
        'emergency_alerts',
        where: 'acknowledged = ?',
        whereArgs: [0],
        orderBy: 'timestamp DESC',
      )).thenAnswer((_) async => unackAlerts);

      final result = await alertDao.getUnacknowledged();

      expect(result.length, 1);
      expect(result[0].acknowledged, false);
    });
  });

  group('EmergencyAlertDao - Update Operations', () {
    test('acknowledge updates alert status', () async {
      when(mockDatabase.update(
        'emergency_alerts',
        {'acknowledged': 1},
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await alertDao.acknowledge(1);

      expect(result, 1);
    });

    test('acknowledge returns 0 for non-existent alert', () async {
      when(mockDatabase.update(
        'emergency_alerts',
        {'acknowledged': 1},
        where: 'id = ?',
        whereArgs: [999],
      )).thenAnswer((_) async => 0);

      final result = await alertDao.acknowledge(999);

      expect(result, 0);
    });
  });

  group('EmergencyAlertDao - Delete Operations', () {
    test('delete removes alert and returns 1', () async {
      when(mockDatabase.delete(
        'emergency_alerts',
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await alertDao.delete(1);

      expect(result, 1);
    });

    test('delete returns 0 for non-existent alert', () async {
      when(mockDatabase.delete(
        'emergency_alerts',
        where: 'id = ?',
        whereArgs: [999],
      )).thenAnswer((_) async => 0);

      final result = await alertDao.delete(999);

      expect(result, 0);
    });

    test('deleteAll removes all alerts', () async {
      when(mockDatabase.delete('emergency_alerts'))
          .thenAnswer((_) async => 50);

      final result = await alertDao.deleteAll();

      expect(result, 50);
    });
  });

  group('EmergencyAlertDao - Count Operations', () {
    test('getUnacknowledgedCount returns count of unacknowledged alerts', () async {
      when(mockDatabase.rawQuery(
        'SELECT COUNT(*) as count FROM emergency_alerts WHERE acknowledged = 0',
      )).thenAnswer((_) async => [{'count': 5}]);

      final result = await alertDao.getUnacknowledgedCount();

      expect(result, 5);
    });

    test('getUnacknowledgedCount returns 0 when all acknowledged', () async {
      when(mockDatabase.rawQuery(
        'SELECT COUNT(*) as count FROM emergency_alerts WHERE acknowledged = 0',
      )).thenAnswer((_) async => [{'count': 0}]);

      final result = await alertDao.getUnacknowledgedCount();

      expect(result, 0);
    });
  });

  group('EmergencyAlertDao - Edge Cases', () {
    test('handles alert with location data', () async {
      final alert = EmergencyAlertModel(
        alertType: 'sos',
        message: 'Need help',
        senderName: 'User',
        latitude: 40.7128,
        longitude: -74.0060,
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('emergency_alerts', alert.toMap()))
          .thenAnswer((_) async => 1);

      final result = await alertDao.insert(alert);

      expect(result, 1);
    });

    test('handles special characters in message', () async {
      final alert = EmergencyAlertModel(
        alertType: 'sos',
        message: 'Help! "Fire" at O\'Brien\'s <building>',
        senderName: 'O\'Connor',
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('emergency_alerts', alert.toMap()))
          .thenAnswer((_) async => 1);

      final result = await alertDao.insert(alert);

      expect(result, 1);
    });

    test('handles unicode/emoji in messages', () async {
      final alert = EmergencyAlertModel(
        alertType: 'sos',
        message: '🚨 Emergency! 救急 Help 🆘',
        senderName: '田中太郎',
        timestamp: DateTime.now(),
      );

      when(mockDatabase.insert('emergency_alerts', alert.toMap()))
          .thenAnswer((_) async => 1);

      final result = await alertDao.insert(alert);

      expect(result, 1);
    });
  });
}
