import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/database/models/user_model.dart';

void main() {
  group('UserModel', () {
    group('Constructor', () {
      test('creates UserModel with required fields', () {
        final user = UserModel(
          name: 'John Doe',
          bloodType: 'O+',
          primaryPhone: '+1234567890',
        );

        expect(user.name, 'John Doe');
        expect(user.bloodType, 'O+');
        expect(user.primaryPhone, '+1234567890');
        expect(user.id, isNull);
      });

      test('creates UserModel with all fields including id', () {
        final user = UserModel(
          id: 1,
          name: 'Jane Smith',
          bloodType: 'A-',
          primaryPhone: '+0987654321',
        );

        expect(user.id, 1);
        expect(user.name, 'Jane Smith');
        expect(user.bloodType, 'A-');
        expect(user.primaryPhone, '+0987654321');
      });
    });

    group('toMap', () {
      test('converts UserModel to Map correctly', () {
        final user = UserModel(
          id: 1,
          name: 'John Doe',
          bloodType: 'O+',
          primaryPhone: '+1234567890',
        );

        final map = user.toMap();

        expect(map['id'], 1);
        expect(map['name'], 'John Doe');
        expect(map['bloodType'], 'O+');
        expect(map['primaryPhone'], '+1234567890');
      });

      test('includes null id when not set', () {
        final user = UserModel(
          name: 'John Doe',
          bloodType: 'O+',
          primaryPhone: '+1234567890',
        );

        final map = user.toMap();

        expect(map['id'], isNull);
      });
    });

    group('fromMap', () {
      test('creates UserModel from Map correctly', () {
        final map = {
          'id': 1,
          'name': 'John Doe',
          'bloodType': 'O+',
          'primaryPhone': '+1234567890',
        };

        final user = UserModel.fromMap(map);

        expect(user.id, 1);
        expect(user.name, 'John Doe');
        expect(user.bloodType, 'O+');
        expect(user.primaryPhone, '+1234567890');
      });

      test('handles null id from Map', () {
        final map = {
          'id': null,
          'name': 'Jane Smith',
          'bloodType': 'B+',
          'primaryPhone': '+1111111111',
        };

        final user = UserModel.fromMap(map);

        expect(user.id, isNull);
        expect(user.name, 'Jane Smith');
      });
    });

    group('copyWith', () {
      test('creates copy with updated name', () {
        final user = UserModel(
          id: 1,
          name: 'John Doe',
          bloodType: 'O+',
          primaryPhone: '+1234567890',
        );

        final updatedUser = user.copyWith(name: 'John Smith');

        expect(updatedUser.name, 'John Smith');
        expect(updatedUser.id, 1);
        expect(updatedUser.bloodType, 'O+');
        expect(updatedUser.primaryPhone, '+1234567890');
      });

      test('creates copy with multiple updated fields', () {
        final user = UserModel(
          id: 1,
          name: 'John Doe',
          bloodType: 'O+',
          primaryPhone: '+1234567890',
        );

        final updatedUser = user.copyWith(
          name: 'Jane Doe',
          bloodType: 'A+',
        );

        expect(updatedUser.name, 'Jane Doe');
        expect(updatedUser.bloodType, 'A+');
        expect(updatedUser.id, 1);
        expect(updatedUser.primaryPhone, '+1234567890');
      });

      test('creates identical copy when no parameters provided', () {
        final user = UserModel(
          id: 1,
          name: 'John Doe',
          bloodType: 'O+',
          primaryPhone: '+1234567890',
        );

        final copy = user.copyWith();

        expect(copy.id, user.id);
        expect(copy.name, user.name);
        expect(copy.bloodType, user.bloodType);
        expect(copy.primaryPhone, user.primaryPhone);
      });
    });

    group('Round trip (toMap -> fromMap)', () {
      test('preserves all data through serialization', () {
        final original = UserModel(
          id: 42,
          name: 'Test User',
          bloodType: 'AB+',
          primaryPhone: '+9999999999',
        );

        final map = original.toMap();
        final restored = UserModel.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.name, original.name);
        expect(restored.bloodType, original.bloodType);
        expect(restored.primaryPhone, original.primaryPhone);
      });
    });
  });

  group('EmergencyContactModel', () {
    group('Constructor', () {
      test('creates EmergencyContactModel with required fields', () {
        final contact = EmergencyContactModel(
          userId: 1,
          name: 'Emergency Contact',
          phone: '+1234567890',
          displayOrder: 0,
        );

        expect(contact.userId, 1);
        expect(contact.name, 'Emergency Contact');
        expect(contact.phone, '+1234567890');
        expect(contact.displayOrder, 0);
        expect(contact.id, isNull);
      });

      test('creates EmergencyContactModel with all fields', () {
        final contact = EmergencyContactModel(
          id: 1,
          userId: 2,
          name: 'John Emergency',
          phone: '+0987654321',
          displayOrder: 1,
        );

        expect(contact.id, 1);
        expect(contact.userId, 2);
        expect(contact.displayOrder, 1);
      });
    });

    group('toMap', () {
      test('converts EmergencyContactModel to Map correctly', () {
        final contact = EmergencyContactModel(
          id: 1,
          userId: 2,
          name: 'Emergency Contact',
          phone: '+1234567890',
          displayOrder: 0,
        );

        final map = contact.toMap();

        expect(map['id'], 1);
        expect(map['userId'], 2);
        expect(map['name'], 'Emergency Contact');
        expect(map['phone'], '+1234567890');
        expect(map['displayOrder'], 0);
      });
    });

    group('fromMap', () {
      test('creates EmergencyContactModel from Map correctly', () {
        final map = {
          'id': 1,
          'userId': 2,
          'name': 'Emergency Contact',
          'phone': '+1234567890',
          'displayOrder': 0,
        };

        final contact = EmergencyContactModel.fromMap(map);

        expect(contact.id, 1);
        expect(contact.userId, 2);
        expect(contact.name, 'Emergency Contact');
        expect(contact.phone, '+1234567890');
        expect(contact.displayOrder, 0);
      });
    });

    group('Round trip (toMap -> fromMap)', () {
      test('preserves all data through serialization', () {
        final original = EmergencyContactModel(
          id: 10,
          userId: 5,
          name: 'Test Contact',
          phone: '+5555555555',
          displayOrder: 3,
        );

        final map = original.toMap();
        final restored = EmergencyContactModel.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.userId, original.userId);
        expect(restored.name, original.name);
        expect(restored.phone, original.phone);
        expect(restored.displayOrder, original.displayOrder);
      });
    });
  });
}
