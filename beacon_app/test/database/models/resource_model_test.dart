import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/database/models/resource_model.dart';

void main() {
  group('ResourceModel', () {
    group('Constructor', () {
      test('creates ResourceModel with required fields only', () {
        final resource = ResourceModel(
          type: 'medical',
          quantity: 10,
          status: 'available',
          timestamp: '2025-12-20T10:00:00.000Z',
        );

        expect(resource.type, 'medical');
        expect(resource.quantity, 10);
        expect(resource.status, 'available');
        expect(resource.timestamp, '2025-12-20T10:00:00.000Z');
        expect(resource.id, isNull);
        expect(resource.userId, isNull);
      });

      test('creates ResourceModel with all P2P fields', () {
        final resource = ResourceModel(
          id: 1,
          userId: 2,
          type: 'food',
          quantity: 5,
          status: 'pending',
          timestamp: '2025-12-20T11:00:00.000Z',
          deviceId: 'device-123',
          deviceName: 'John\'s Phone',
          senderPhoneNumber: '+1234567890',
          item: 'Water bottles',
          action: 'offer',
          category: 'food',
          description: 'Fresh water bottles',
          responseStatus: 'pending',
          requestId: 'req-456',
        );

        expect(resource.id, 1);
        expect(resource.userId, 2);
        expect(resource.deviceId, 'device-123');
        expect(resource.deviceName, 'John\'s Phone');
        expect(resource.senderPhoneNumber, '+1234567890');
        expect(resource.item, 'Water bottles');
        expect(resource.action, 'offer');
        expect(resource.category, 'food');
        expect(resource.description, 'Fresh water bottles');
        expect(resource.responseStatus, 'pending');
        expect(resource.requestId, 'req-456');
      });
    });

    group('toMap', () {
      test('converts ResourceModel to Map with all fields', () {
        final resource = ResourceModel(
          id: 1,
          userId: 2,
          type: 'medical',
          quantity: 10,
          status: 'available',
          timestamp: '2025-12-20T10:00:00.000Z',
          deviceId: 'device-123',
          deviceName: 'Test Device',
          senderPhoneNumber: '+1234567890',
          item: 'Bandages',
          action: 'offer',
          category: 'medical',
          description: 'First aid bandages',
          responseStatus: 'accepted',
          requestId: 'req-789',
        );

        final map = resource.toMap();

        expect(map['id'], 1);
        expect(map['userId'], 2);
        expect(map['type'], 'medical');
        expect(map['quantity'], 10);
        expect(map['status'], 'available');
        expect(map['timestamp'], '2025-12-20T10:00:00.000Z');
        expect(map['deviceId'], 'device-123');
        expect(map['deviceName'], 'Test Device');
        expect(map['senderPhoneNumber'], '+1234567890');
        expect(map['item'], 'Bandages');
        expect(map['action'], 'offer');
        expect(map['category'], 'medical');
        expect(map['description'], 'First aid bandages');
        expect(map['responseStatus'], 'accepted');
        expect(map['requestId'], 'req-789');
      });

      test('includes null optional fields in Map', () {
        final resource = ResourceModel(
          type: 'shelter',
          quantity: 1,
          status: 'available',
          timestamp: '2025-12-20T10:00:00.000Z',
        );

        final map = resource.toMap();

        expect(map.containsKey('id'), true);
        expect(map['id'], isNull);
        expect(map['deviceId'], isNull);
        expect(map['item'], isNull);
      });
    });

    group('fromMap', () {
      test('creates ResourceModel from Map with all fields', () {
        final map = {
          'id': 1,
          'userId': 2,
          'type': 'medical',
          'quantity': 10,
          'status': 'available',
          'timestamp': '2025-12-20T10:00:00.000Z',
          'deviceId': 'device-123',
          'deviceName': 'Test Device',
          'senderPhoneNumber': '+1234567890',
          'item': 'Bandages',
          'action': 'offer',
          'category': 'medical',
          'description': 'First aid',
          'responseStatus': 'pending',
          'requestId': 'req-123',
        };

        final resource = ResourceModel.fromMap(map);

        expect(resource.id, 1);
        expect(resource.userId, 2);
        expect(resource.type, 'medical');
        expect(resource.quantity, 10);
        expect(resource.status, 'available');
        expect(resource.deviceId, 'device-123');
        expect(resource.item, 'Bandages');
        expect(resource.action, 'offer');
      });

      test('handles null optional fields from Map', () {
        final map = {
          'id': null,
          'userId': null,
          'type': 'food',
          'quantity': 5,
          'status': 'pending',
          'timestamp': '2025-12-20T10:00:00.000Z',
          'deviceId': null,
          'deviceName': null,
          'senderPhoneNumber': null,
          'item': null,
          'action': null,
          'category': null,
          'description': null,
          'responseStatus': null,
          'requestId': null,
        };

        final resource = ResourceModel.fromMap(map);

        expect(resource.id, isNull);
        expect(resource.userId, isNull);
        expect(resource.deviceId, isNull);
        expect(resource.item, isNull);
      });
    });

    group('fromJson', () {
      test('creates ResourceModel from JSON (same as fromMap)', () {
        final json = {
          'id': 1,
          'userId': 2,
          'type': 'shelter',
          'quantity': 3,
          'status': 'available',
          'timestamp': '2025-12-20T12:00:00.000Z',
          'deviceId': 'device-abc',
          'deviceName': 'Phone ABC',
          'senderPhoneNumber': '+9999999999',
          'item': 'Tent',
          'action': 'offer',
          'category': 'shelter',
          'description': 'Large tent',
          'responseStatus': 'fulfilled',
          'requestId': null,
        };

        final resource = ResourceModel.fromJson(json);

        expect(resource.id, 1);
        expect(resource.type, 'shelter');
        expect(resource.item, 'Tent');
        expect(resource.action, 'offer');
        expect(resource.responseStatus, 'fulfilled');
      });
    });

    group('Round trip (toMap -> fromMap)', () {
      test('preserves all data through serialization', () {
        final original = ResourceModel(
          id: 42,
          userId: 10,
          type: 'medical',
          quantity: 100,
          status: 'available',
          timestamp: '2025-12-20T15:30:00.000Z',
          deviceId: 'device-xyz',
          deviceName: 'Emergency Phone',
          senderPhoneNumber: '+1112223333',
          item: 'First Aid Kit',
          action: 'offer',
          category: 'medical',
          description: 'Complete first aid kit',
          responseStatus: 'pending',
          requestId: 'req-original',
        );

        final map = original.toMap();
        final restored = ResourceModel.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.userId, original.userId);
        expect(restored.type, original.type);
        expect(restored.quantity, original.quantity);
        expect(restored.status, original.status);
        expect(restored.timestamp, original.timestamp);
        expect(restored.deviceId, original.deviceId);
        expect(restored.deviceName, original.deviceName);
        expect(restored.senderPhoneNumber, original.senderPhoneNumber);
        expect(restored.item, original.item);
        expect(restored.action, original.action);
        expect(restored.category, original.category);
        expect(restored.description, original.description);
        expect(restored.responseStatus, original.responseStatus);
        expect(restored.requestId, original.requestId);
      });
    });

    group('Resource types and actions', () {
      test('supports offer action', () {
        final resource = ResourceModel(
          type: 'medical',
          quantity: 5,
          status: 'active',
          timestamp: '2025-12-20T10:00:00.000Z',
          action: 'offer',
        );

        expect(resource.action, 'offer');
      });

      test('supports request action', () {
        final resource = ResourceModel(
          type: 'food',
          quantity: 10,
          status: 'active',
          timestamp: '2025-12-20T10:00:00.000Z',
          action: 'request',
        );

        expect(resource.action, 'request');
      });

      test('supports different categories', () {
        final medicalResource = ResourceModel(
          type: 'medical',
          quantity: 1,
          status: 'active',
          timestamp: '2025-12-20T10:00:00.000Z',
          category: 'medical',
        );

        final shelterResource = ResourceModel(
          type: 'shelter',
          quantity: 1,
          status: 'active',
          timestamp: '2025-12-20T10:00:00.000Z',
          category: 'shelter',
        );

        final foodResource = ResourceModel(
          type: 'food',
          quantity: 1,
          status: 'active',
          timestamp: '2025-12-20T10:00:00.000Z',
          category: 'food',
        );

        expect(medicalResource.category, 'medical');
        expect(shelterResource.category, 'shelter');
        expect(foodResource.category, 'food');
      });

      test('supports different response statuses', () {
        final statuses = ['pending', 'accepted', 'rejected', 'fulfilled'];

        for (final status in statuses) {
          final resource = ResourceModel(
            type: 'medical',
            quantity: 1,
            status: 'active',
            timestamp: '2025-12-20T10:00:00.000Z',
            responseStatus: status,
          );

          expect(resource.responseStatus, status);
        }
      });
    });
  });
}
