import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:beacon_app/database/models/user_model.dart';

// Generate mocks for Database
@GenerateMocks([Database, Batch])
import 'user_dao_test.mocks.dart';

/// A testable version of UserDao that accepts a mock database
class TestableUserDao {
  final Database _db;

  TestableUserDao(this._db);

  Future<int> insertUser(UserModel user) async {
    return await _db.insert('users', user.toMap());
  }

  Future<UserModel?> getUser() async {
    final maps = await _db.query('users', limit: 1);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<int> updateUser(UserModel user) async {
    return await _db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    return await _db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertEmergencyContact(EmergencyContactModel contact) async {
    return await _db.insert('emergency_contacts', contact.toMap());
  }

  Future<List<EmergencyContactModel>> getEmergencyContacts(int userId) async {
    final maps = await _db.query(
      'emergency_contacts',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'displayOrder ASC',
    );
    return maps.map((map) => EmergencyContactModel.fromMap(map)).toList();
  }

  Future<int> updateEmergencyContact(EmergencyContactModel contact) async {
    return await _db.update(
      'emergency_contacts',
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  Future<int> deleteEmergencyContact(int id) async {
    return await _db.delete(
      'emergency_contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateEmergencyContactsOrder(List<EmergencyContactModel> contacts, Batch batch) async {
    for (var i = 0; i < contacts.length; i++) {
      batch.update(
        'emergency_contacts',
        {'displayOrder': i},
        where: 'id = ?',
        whereArgs: [contacts[i].id],
      );
    }
    await batch.commit(noResult: true);
  }
}

void main() {
  late MockDatabase mockDatabase;
  late MockBatch mockBatch;
  late TestableUserDao userDao;

  setUp(() {
    mockDatabase = MockDatabase();
    mockBatch = MockBatch();
    userDao = TestableUserDao(mockDatabase);
  });

  group('UserDao - Insert Operations', () {
    test('insertUser inserts user and returns id', () async {
      final user = UserModel(
        name: 'John Doe',
        bloodType: 'O+',
        primaryPhone: '+1234567890',
      );

      when(mockDatabase.insert('users', user.toMap()))
          .thenAnswer((_) async => 1);

      final result = await userDao.insertUser(user);

      expect(result, 1);
      verify(mockDatabase.insert('users', user.toMap())).called(1);
    });

    test('insertUser handles database error', () async {
      final user = UserModel(
        name: 'John Doe',
        bloodType: 'O+',
        primaryPhone: '+1234567890',
      );

      when(mockDatabase.insert('users', user.toMap()))
          .thenThrow(Exception('Database error'));

      expect(
        () => userDao.insertUser(user),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('UserDao - Query Operations', () {
    test('getUser returns user when exists', () async {
      final userMap = {
        'id': 1,
        'name': 'John Doe',
        'bloodType': 'O+',
        'primaryPhone': '+1234567890',
      };

      when(mockDatabase.query('users', limit: 1))
          .thenAnswer((_) async => [userMap]);

      final result = await userDao.getUser();

      expect(result, isNotNull);
      expect(result!.id, 1);
      expect(result.name, 'John Doe');
      expect(result.bloodType, 'O+');
      expect(result.primaryPhone, '+1234567890');
      verify(mockDatabase.query('users', limit: 1)).called(1);
    });

    test('getUser returns null when no user exists', () async {
      when(mockDatabase.query('users', limit: 1))
          .thenAnswer((_) async => []);

      final result = await userDao.getUser();

      expect(result, isNull);
      verify(mockDatabase.query('users', limit: 1)).called(1);
    });

    test('getUser handles database error', () async {
      when(mockDatabase.query('users', limit: 1))
          .thenThrow(Exception('Database error'));

      expect(
        () => userDao.getUser(),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('UserDao - Update Operations', () {
    test('updateUser updates user and returns affected rows', () async {
      final user = UserModel(
        id: 1,
        name: 'John Updated',
        bloodType: 'A+',
        primaryPhone: '+0987654321',
      );

      when(mockDatabase.update(
        'users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      )).thenAnswer((_) async => 1);

      final result = await userDao.updateUser(user);

      expect(result, 1);
      verify(mockDatabase.update(
        'users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      )).called(1);
    });

    test('updateUser returns 0 when user not found', () async {
      final user = UserModel(
        id: 999,
        name: 'Non-existent',
        bloodType: 'B+',
        primaryPhone: '+1111111111',
      );

      when(mockDatabase.update(
        'users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      )).thenAnswer((_) async => 0);

      final result = await userDao.updateUser(user);

      expect(result, 0);
    });
  });

  group('UserDao - Delete Operations', () {
    test('deleteUser deletes user and returns affected rows', () async {
      when(mockDatabase.delete(
        'users',
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await userDao.deleteUser(1);

      expect(result, 1);
      verify(mockDatabase.delete(
        'users',
        where: 'id = ?',
        whereArgs: [1],
      )).called(1);
    });

    test('deleteUser returns 0 when user not found', () async {
      when(mockDatabase.delete(
        'users',
        where: 'id = ?',
        whereArgs: [999],
      )).thenAnswer((_) async => 0);

      final result = await userDao.deleteUser(999);

      expect(result, 0);
    });
  });

  group('UserDao - Emergency Contact Operations', () {
    test('insertEmergencyContact inserts contact and returns id', () async {
      final contact = EmergencyContactModel(
        userId: 1,
        name: 'Emergency Contact',
        phone: '+1234567890',
        displayOrder: 0,
      );

      when(mockDatabase.insert('emergency_contacts', contact.toMap()))
          .thenAnswer((_) async => 1);

      final result = await userDao.insertEmergencyContact(contact);

      expect(result, 1);
      verify(mockDatabase.insert('emergency_contacts', contact.toMap())).called(1);
    });

    test('getEmergencyContacts returns list of contacts', () async {
      final contactMaps = [
        {
          'id': 1,
          'userId': 1,
          'name': 'Contact 1',
          'phone': '+1111111111',
          'displayOrder': 0,
        },
        {
          'id': 2,
          'userId': 1,
          'name': 'Contact 2',
          'phone': '+2222222222',
          'displayOrder': 1,
        },
      ];

      when(mockDatabase.query(
        'emergency_contacts',
        where: 'userId = ?',
        whereArgs: [1],
        orderBy: 'displayOrder ASC',
      )).thenAnswer((_) async => contactMaps);

      final result = await userDao.getEmergencyContacts(1);

      expect(result.length, 2);
      expect(result[0].name, 'Contact 1');
      expect(result[1].name, 'Contact 2');
      expect(result[0].displayOrder, 0);
      expect(result[1].displayOrder, 1);
    });

    test('getEmergencyContacts returns empty list when no contacts', () async {
      when(mockDatabase.query(
        'emergency_contacts',
        where: 'userId = ?',
        whereArgs: [1],
        orderBy: 'displayOrder ASC',
      )).thenAnswer((_) async => []);

      final result = await userDao.getEmergencyContacts(1);

      expect(result, isEmpty);
    });

    test('updateEmergencyContact updates contact', () async {
      final contact = EmergencyContactModel(
        id: 1,
        userId: 1,
        name: 'Updated Contact',
        phone: '+9999999999',
        displayOrder: 0,
      );

      when(mockDatabase.update(
        'emergency_contacts',
        contact.toMap(),
        where: 'id = ?',
        whereArgs: [contact.id],
      )).thenAnswer((_) async => 1);

      final result = await userDao.updateEmergencyContact(contact);

      expect(result, 1);
    });

    test('deleteEmergencyContact deletes contact', () async {
      when(mockDatabase.delete(
        'emergency_contacts',
        where: 'id = ?',
        whereArgs: [1],
      )).thenAnswer((_) async => 1);

      final result = await userDao.deleteEmergencyContact(1);

      expect(result, 1);
    });

    test('updateEmergencyContactsOrder updates order using batch', () async {
      final contacts = [
        EmergencyContactModel(id: 2, userId: 1, name: 'B', phone: '+222', displayOrder: 0),
        EmergencyContactModel(id: 1, userId: 1, name: 'A', phone: '+111', displayOrder: 1),
      ];

      when(mockBatch.commit(noResult: true)).thenAnswer((_) async => []);

      await userDao.updateEmergencyContactsOrder(contacts, mockBatch);

      verify(mockBatch.update(
        'emergency_contacts',
        {'displayOrder': 0},
        where: 'id = ?',
        whereArgs: [2],
      )).called(1);

      verify(mockBatch.update(
        'emergency_contacts',
        {'displayOrder': 1},
        where: 'id = ?',
        whereArgs: [1],
      )).called(1);

      verify(mockBatch.commit(noResult: true)).called(1);
    });
  });

  group('UserDao - Edge Cases', () {
    test('handles special characters in user name', () async {
      final user = UserModel(
        name: "John O'Brien-Smith",
        bloodType: 'AB-',
        primaryPhone: '+1234567890',
      );

      when(mockDatabase.insert('users', user.toMap()))
          .thenAnswer((_) async => 1);

      final result = await userDao.insertUser(user);

      expect(result, 1);
    });

    test('handles empty phone number', () async {
      final user = UserModel(
        name: 'Test User',
        bloodType: 'O+',
        primaryPhone: '',
      );

      when(mockDatabase.insert('users', user.toMap()))
          .thenAnswer((_) async => 1);

      final result = await userDao.insertUser(user);

      expect(result, 1);
    });

    test('handles unicode characters in name', () async {
      final user = UserModel(
        name: '日本語ユーザー',
        bloodType: 'A+',
        primaryPhone: '+81123456789',
      );

      when(mockDatabase.insert('users', user.toMap()))
          .thenAnswer((_) async => 1);

      final result = await userDao.insertUser(user);

      expect(result, 1);
    });
  });
}
