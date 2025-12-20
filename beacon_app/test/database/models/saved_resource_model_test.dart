import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/database/models/saved_resource_model.dart';

void main() {
  group('SavedResourceModel', () {
    final testDateTime = DateTime(2025, 12, 20, 10, 30, 0);

    group('Constructor', () {
      test('creates SavedResourceModel with required fields', () {
        final resource = SavedResourceModel(
          type: 'offer',
          category: 'Medical',
          item: 'First Aid Kit',
          quantity: 5,
          ownerName: 'John Doe',
          timestamp: testDateTime,
        );

        expect(resource.type, 'offer');
        expect(resource.category, 'Medical');
        expect(resource.item, 'First Aid Kit');
        expect(resource.quantity, 5);
        expect(resource.ownerName, 'John Doe');
        expect(resource.timestamp, testDateTime);
        expect(resource.status, 'active');
        expect(resource.id, isNull);
        expect(resource.roomId, isNull);
        expect(resource.description, isNull);
        expect(resource.urgency, isNull);
        expect(resource.ownerPhone, isNull);
      });

      test('creates SavedResourceModel with all fields', () {
        final resource = SavedResourceModel(
          id: 1,
          roomId: 'room-123',
          type: 'request',
          category: 'Food',
          item: 'Water Bottles',
          quantity: 100,
          description: 'Clean drinking water needed',
          urgency: 'High',
          ownerName: 'Jane Smith',
          ownerPhone: '+1234567890',
          status: 'fulfilled',
          timestamp: testDateTime,
        );

        expect(resource.id, 1);
        expect(resource.roomId, 'room-123');
        expect(resource.type, 'request');
        expect(resource.category, 'Food');
        expect(resource.item, 'Water Bottles');
        expect(resource.quantity, 100);
        expect(resource.description, 'Clean drinking water needed');
        expect(resource.urgency, 'High');
        expect(resource.ownerName, 'Jane Smith');
        expect(resource.ownerPhone, '+1234567890');
        expect(resource.status, 'fulfilled');
      });
    });

    group('toMap', () {
      test('converts SavedResourceModel to Map correctly', () {
        final resource = SavedResourceModel(
          id: 1,
          roomId: 'room-456',
          type: 'offer',
          category: 'Shelter',
          item: 'Tent',
          quantity: 3,
          description: 'Large family tents',
          urgency: 'Medium',
          ownerName: 'Emergency Services',
          ownerPhone: '+9999999999',
          status: 'active',
          timestamp: testDateTime,
        );

        final map = resource.toMap();

        expect(map['id'], 1);
        expect(map['roomId'], 'room-456');
        expect(map['type'], 'offer');
        expect(map['category'], 'Shelter');
        expect(map['item'], 'Tent');
        expect(map['quantity'], 3);
        expect(map['description'], 'Large family tents');
        expect(map['urgency'], 'Medium');
        expect(map['ownerName'], 'Emergency Services');
        expect(map['ownerPhone'], '+9999999999');
        expect(map['status'], 'active');
        expect(map['timestamp'], testDateTime.toIso8601String());
      });

      test('includes null optional fields in Map', () {
        final resource = SavedResourceModel(
          type: 'offer',
          category: 'Medical',
          item: 'Bandages',
          quantity: 10,
          ownerName: 'User',
          timestamp: testDateTime,
        );

        final map = resource.toMap();

        expect(map.containsKey('id'), true);
        expect(map['id'], isNull);
        expect(map['roomId'], isNull);
        expect(map['description'], isNull);
        expect(map['urgency'], isNull);
        expect(map['ownerPhone'], isNull);
      });
    });

    group('fromMap', () {
      test('creates SavedResourceModel from Map correctly', () {
        final map = {
          'id': 1,
          'roomId': 'room-123',
          'type': 'request',
          'category': 'Medical',
          'item': 'Painkillers',
          'quantity': 50,
          'description': 'For injured survivors',
          'urgency': 'Critical',
          'ownerName': 'Medical Team',
          'ownerPhone': '+1234567890',
          'status': 'pending',
          'timestamp': '2025-12-20T10:30:00.000',
        };

        final resource = SavedResourceModel.fromMap(map);

        expect(resource.id, 1);
        expect(resource.roomId, 'room-123');
        expect(resource.type, 'request');
        expect(resource.category, 'Medical');
        expect(resource.item, 'Painkillers');
        expect(resource.quantity, 50);
        expect(resource.description, 'For injured survivors');
        expect(resource.urgency, 'Critical');
        expect(resource.ownerName, 'Medical Team');
        expect(resource.ownerPhone, '+1234567890');
        expect(resource.status, 'pending');
      });

      test('handles null optional fields from Map', () {
        final map = {
          'id': null,
          'roomId': null,
          'type': 'offer',
          'category': 'Food',
          'item': 'Canned Food',
          'quantity': 20,
          'description': null,
          'urgency': null,
          'ownerName': 'Donor',
          'ownerPhone': null,
          'status': null,
          'timestamp': '2025-12-20T10:30:00.000',
        };

        final resource = SavedResourceModel.fromMap(map);

        expect(resource.id, isNull);
        expect(resource.roomId, isNull);
        expect(resource.description, isNull);
        expect(resource.urgency, isNull);
        expect(resource.ownerPhone, isNull);
        expect(resource.status, 'active'); // default value
      });

      test('parses timestamp string to DateTime', () {
        final map = {
          'id': 1,
          'roomId': null,
          'type': 'offer',
          'category': 'Medical',
          'item': 'Test',
          'quantity': 1,
          'description': null,
          'urgency': null,
          'ownerName': 'User',
          'ownerPhone': null,
          'status': 'active',
          'timestamp': '2025-12-20T15:45:30.000',
        };

        final resource = SavedResourceModel.fromMap(map);

        expect(resource.timestamp.year, 2025);
        expect(resource.timestamp.month, 12);
        expect(resource.timestamp.day, 20);
        expect(resource.timestamp.hour, 15);
        expect(resource.timestamp.minute, 45);
        expect(resource.timestamp.second, 30);
      });
    });

    group('copyWith', () {
      test('creates copy with updated quantity', () {
        final original = SavedResourceModel(
          id: 1,
          type: 'offer',
          category: 'Medical',
          item: 'Bandages',
          quantity: 10,
          ownerName: 'User',
          timestamp: testDateTime,
        );

        final updated = original.copyWith(quantity: 20);

        expect(updated.quantity, 20);
        expect(updated.id, original.id);
        expect(updated.item, original.item);
      });

      test('creates copy with updated status', () {
        final original = SavedResourceModel(
          type: 'request',
          category: 'Food',
          item: 'Water',
          quantity: 50,
          ownerName: 'User',
          status: 'active',
          timestamp: testDateTime,
        );

        final updated = original.copyWith(status: 'fulfilled');

        expect(updated.status, 'fulfilled');
        expect(updated.type, original.type);
      });

      test('creates copy with multiple updated fields', () {
        final original = SavedResourceModel(
          type: 'offer',
          category: 'Medical',
          item: 'First Aid Kit',
          quantity: 5,
          ownerName: 'Original Owner',
          timestamp: testDateTime,
        );

        final updated = original.copyWith(
          quantity: 10,
          description: 'Updated description',
          urgency: 'High',
        );

        expect(updated.quantity, 10);
        expect(updated.description, 'Updated description');
        expect(updated.urgency, 'High');
        expect(updated.type, original.type);
        expect(updated.item, original.item);
      });

      test('creates identical copy when no parameters provided', () {
        final original = SavedResourceModel(
          id: 1,
          roomId: 'room-123',
          type: 'offer',
          category: 'Shelter',
          item: 'Tent',
          quantity: 2,
          description: 'Family tent',
          urgency: 'Low',
          ownerName: 'Owner',
          ownerPhone: '+1234567890',
          status: 'active',
          timestamp: testDateTime,
        );

        final copy = original.copyWith();

        expect(copy.id, original.id);
        expect(copy.roomId, original.roomId);
        expect(copy.type, original.type);
        expect(copy.category, original.category);
        expect(copy.item, original.item);
        expect(copy.quantity, original.quantity);
        expect(copy.description, original.description);
        expect(copy.urgency, original.urgency);
        expect(copy.ownerName, original.ownerName);
        expect(copy.ownerPhone, original.ownerPhone);
        expect(copy.status, original.status);
        expect(copy.timestamp, original.timestamp);
      });
    });

    group('Resource types', () {
      test('supports offer type', () {
        final resource = SavedResourceModel(
          type: 'offer',
          category: 'Medical',
          item: 'Medicine',
          quantity: 10,
          ownerName: 'Donor',
          timestamp: testDateTime,
        );
        expect(resource.type, 'offer');
      });

      test('supports request type', () {
        final resource = SavedResourceModel(
          type: 'request',
          category: 'Food',
          item: 'Water',
          quantity: 100,
          ownerName: 'Requester',
          timestamp: testDateTime,
        );
        expect(resource.type, 'request');
      });
    });

    group('Categories', () {
      test('supports Medical category', () {
        final resource = SavedResourceModel(
          type: 'offer',
          category: 'Medical',
          item: 'Bandages',
          quantity: 50,
          ownerName: 'User',
          timestamp: testDateTime,
        );
        expect(resource.category, 'Medical');
      });

      test('supports Food category', () {
        final resource = SavedResourceModel(
          type: 'offer',
          category: 'Food',
          item: 'Canned Goods',
          quantity: 30,
          ownerName: 'User',
          timestamp: testDateTime,
        );
        expect(resource.category, 'Food');
      });

      test('supports Shelter category', () {
        final resource = SavedResourceModel(
          type: 'offer',
          category: 'Shelter',
          item: 'Blankets',
          quantity: 20,
          ownerName: 'User',
          timestamp: testDateTime,
        );
        expect(resource.category, 'Shelter');
      });
    });

    group('Urgency levels', () {
      test('supports Low urgency', () {
        final resource = SavedResourceModel(
          type: 'request',
          category: 'Medical',
          item: 'Vitamins',
          quantity: 10,
          ownerName: 'User',
          urgency: 'Low',
          timestamp: testDateTime,
        );
        expect(resource.urgency, 'Low');
      });

      test('supports Medium urgency', () {
        final resource = SavedResourceModel(
          type: 'request',
          category: 'Food',
          item: 'Food',
          quantity: 20,
          ownerName: 'User',
          urgency: 'Medium',
          timestamp: testDateTime,
        );
        expect(resource.urgency, 'Medium');
      });

      test('supports High urgency', () {
        final resource = SavedResourceModel(
          type: 'request',
          category: 'Medical',
          item: 'Painkillers',
          quantity: 30,
          ownerName: 'User',
          urgency: 'High',
          timestamp: testDateTime,
        );
        expect(resource.urgency, 'High');
      });

      test('supports Critical urgency', () {
        final resource = SavedResourceModel(
          type: 'request',
          category: 'Medical',
          item: 'Blood',
          quantity: 5,
          ownerName: 'User',
          urgency: 'Critical',
          timestamp: testDateTime,
        );
        expect(resource.urgency, 'Critical');
      });
    });

    group('Status values', () {
      test('supports active status', () {
        final resource = SavedResourceModel(
          type: 'offer',
          category: 'Medical',
          item: 'Medicine',
          quantity: 10,
          ownerName: 'User',
          status: 'active',
          timestamp: testDateTime,
        );
        expect(resource.status, 'active');
      });

      test('supports fulfilled status', () {
        final resource = SavedResourceModel(
          type: 'request',
          category: 'Food',
          item: 'Water',
          quantity: 50,
          ownerName: 'User',
          status: 'fulfilled',
          timestamp: testDateTime,
        );
        expect(resource.status, 'fulfilled');
      });

      test('supports expired status', () {
        final resource = SavedResourceModel(
          type: 'offer',
          category: 'Food',
          item: 'Perishables',
          quantity: 10,
          ownerName: 'User',
          status: 'expired',
          timestamp: testDateTime,
        );
        expect(resource.status, 'expired');
      });
    });

    group('Round trip (toMap -> fromMap)', () {
      test('preserves all data through serialization', () {
        final original = SavedResourceModel(
          id: 42,
          roomId: 'room-emergency-123',
          type: 'request',
          category: 'Medical',
          item: 'Emergency Medical Supplies',
          quantity: 100,
          description: 'Urgent need for medical supplies at disaster site',
          urgency: 'Critical',
          ownerName: 'Emergency Response Team',
          ownerPhone: '+1112223333',
          status: 'active',
          timestamp: testDateTime,
        );

        final map = original.toMap();
        final restored = SavedResourceModel.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.roomId, original.roomId);
        expect(restored.type, original.type);
        expect(restored.category, original.category);
        expect(restored.item, original.item);
        expect(restored.quantity, original.quantity);
        expect(restored.description, original.description);
        expect(restored.urgency, original.urgency);
        expect(restored.ownerName, original.ownerName);
        expect(restored.ownerPhone, original.ownerPhone);
        expect(restored.status, original.status);
        expect(restored.timestamp.toIso8601String(), original.timestamp.toIso8601String());
      });
    });
  });
}
