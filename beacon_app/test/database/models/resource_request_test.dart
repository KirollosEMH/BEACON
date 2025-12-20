import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/database/models/resource_request.dart';

void main() {
  group('RequestStatus enum', () {
    test('has all expected values', () {
      expect(RequestStatus.values.length, 4);
      expect(RequestStatus.values.contains(RequestStatus.pending), true);
      expect(RequestStatus.values.contains(RequestStatus.approved), true);
      expect(RequestStatus.values.contains(RequestStatus.fulfilled), true);
      expect(RequestStatus.values.contains(RequestStatus.rejected), true);
    });
  });

  group('RequestStatusExtension', () {
    group('displayName', () {
      test('returns correct display name for pending', () {
        expect(RequestStatus.pending.displayName, 'Pending');
      });

      test('returns correct display name for approved', () {
        expect(RequestStatus.approved.displayName, 'Approved');
      });

      test('returns correct display name for fulfilled', () {
        expect(RequestStatus.fulfilled.displayName, 'Fulfilled');
      });

      test('returns correct display name for rejected', () {
        expect(RequestStatus.rejected.displayName, 'Rejected');
      });
    });

    group('color', () {
      test('returns orange for pending', () {
        expect(RequestStatus.pending.color, Colors.orange);
      });

      test('returns blue for approved', () {
        expect(RequestStatus.approved.color, Colors.blue);
      });

      test('returns green for fulfilled', () {
        expect(RequestStatus.fulfilled.color, Colors.green);
      });

      test('returns red for rejected', () {
        expect(RequestStatus.rejected.color, Colors.red);
      });
    });

    group('icon', () {
      test('returns access_time icon for pending', () {
        expect(RequestStatus.pending.icon, Icons.access_time);
      });

      test('returns check_circle_outline icon for approved', () {
        expect(RequestStatus.approved.icon, Icons.check_circle_outline);
      });

      test('returns check_circle icon for fulfilled', () {
        expect(RequestStatus.fulfilled.icon, Icons.check_circle);
      });

      test('returns cancel icon for rejected', () {
        expect(RequestStatus.rejected.icon, Icons.cancel);
      });
    });
  });

  group('ResourceType enum', () {
    test('has all expected values', () {
      expect(ResourceType.values.length, 3);
      expect(ResourceType.values.contains(ResourceType.medical), true);
      expect(ResourceType.values.contains(ResourceType.shelter), true);
      expect(ResourceType.values.contains(ResourceType.food), true);
    });
  });

  group('ResourceTypeExtension', () {
    group('displayName', () {
      test('returns correct display name for medical', () {
        expect(ResourceType.medical.displayName, 'Medical');
      });

      test('returns correct display name for shelter', () {
        expect(ResourceType.shelter.displayName, 'Shelter');
      });

      test('returns correct display name for food', () {
        expect(ResourceType.food.displayName, 'Food');
      });
    });

    group('icon', () {
      test('returns medical_services icon for medical', () {
        expect(ResourceType.medical.icon, Icons.medical_services);
      });

      test('returns house_rounded icon for shelter', () {
        expect(ResourceType.shelter.icon, Icons.house_rounded);
      });

      test('returns restaurant icon for food', () {
        expect(ResourceType.food.icon, Icons.restaurant);
      });
    });
  });

  group('ResourceRequest', () {
    final testDateTime = DateTime(2025, 12, 20, 10, 30, 0);

    group('Constructor', () {
      test('creates ResourceRequest with required fields', () {
        final request = ResourceRequest(
          id: 'req-123',
          userId: 'user-456',
          type: ResourceType.medical,
          itemName: 'First Aid Kit',
          requestedAt: testDateTime,
        );

        expect(request.id, 'req-123');
        expect(request.userId, 'user-456');
        expect(request.type, ResourceType.medical);
        expect(request.itemName, 'First Aid Kit');
        expect(request.requestedAt, testDateTime);
        expect(request.status, RequestStatus.pending);
        expect(request.isOffer, false);
        expect(request.quantity, isNull);
        expect(request.description, isNull);
        expect(request.updatedAt, isNull);
        expect(request.responderId, isNull);
        expect(request.notes, isNull);
      });

      test('creates ResourceRequest with all fields', () {
        final updatedAt = DateTime(2025, 12, 20, 12, 0, 0);
        
        final request = ResourceRequest(
          id: 'req-789',
          userId: 'user-abc',
          type: ResourceType.food,
          itemName: 'Water Bottles',
          quantity: '100',
          description: 'Clean drinking water',
          status: RequestStatus.approved,
          requestedAt: testDateTime,
          updatedAt: updatedAt,
          isOffer: true,
          responderId: 'responder-xyz',
          notes: 'Approved by coordinator',
        );

        expect(request.id, 'req-789');
        expect(request.userId, 'user-abc');
        expect(request.type, ResourceType.food);
        expect(request.itemName, 'Water Bottles');
        expect(request.quantity, '100');
        expect(request.description, 'Clean drinking water');
        expect(request.status, RequestStatus.approved);
        expect(request.requestedAt, testDateTime);
        expect(request.updatedAt, updatedAt);
        expect(request.isOffer, true);
        expect(request.responderId, 'responder-xyz');
        expect(request.notes, 'Approved by coordinator');
      });
    });

    group('copyWith', () {
      test('creates copy with updated status', () {
        final original = ResourceRequest(
          id: 'req-123',
          userId: 'user-456',
          type: ResourceType.medical,
          itemName: 'Bandages',
          requestedAt: testDateTime,
          status: RequestStatus.pending,
        );

        final updated = original.copyWith(status: RequestStatus.approved);

        expect(updated.status, RequestStatus.approved);
        expect(updated.id, original.id);
        expect(updated.userId, original.userId);
        expect(updated.type, original.type);
        expect(updated.itemName, original.itemName);
      });

      test('creates copy with responder and notes', () {
        final original = ResourceRequest(
          id: 'req-123',
          userId: 'user-456',
          type: ResourceType.shelter,
          itemName: 'Tent',
          requestedAt: testDateTime,
        );

        final updatedAt = DateTime.now();
        final updated = original.copyWith(
          status: RequestStatus.rejected,
          responderId: 'coordinator-001',
          notes: 'Insufficient resources',
          updatedAt: updatedAt,
        );

        expect(updated.status, RequestStatus.rejected);
        expect(updated.responderId, 'coordinator-001');
        expect(updated.notes, 'Insufficient resources');
        expect(updated.updatedAt, updatedAt);
      });

      test('creates identical copy when no parameters provided', () {
        final original = ResourceRequest(
          id: 'req-123',
          userId: 'user-456',
          type: ResourceType.food,
          itemName: 'Canned Food',
          quantity: '50',
          description: 'Non-perishable food items',
          status: RequestStatus.fulfilled,
          requestedAt: testDateTime,
          isOffer: true,
          responderId: 'responder-123',
          notes: 'Delivered successfully',
        );

        final copy = original.copyWith();

        expect(copy.id, original.id);
        expect(copy.userId, original.userId);
        expect(copy.type, original.type);
        expect(copy.itemName, original.itemName);
        expect(copy.quantity, original.quantity);
        expect(copy.description, original.description);
        expect(copy.status, original.status);
        expect(copy.requestedAt, original.requestedAt);
        expect(copy.isOffer, original.isOffer);
        expect(copy.responderId, original.responderId);
        expect(copy.notes, original.notes);
      });
    });

    group('actionText getter', () {
      test('returns "Offering" when isOffer is true', () {
        final offer = ResourceRequest(
          id: 'offer-123',
          userId: 'user-456',
          type: ResourceType.medical,
          itemName: 'Medicine',
          requestedAt: testDateTime,
          isOffer: true,
        );

        expect(offer.actionText, 'Offering');
      });

      test('returns "Requesting" when isOffer is false', () {
        final request = ResourceRequest(
          id: 'req-123',
          userId: 'user-456',
          type: ResourceType.food,
          itemName: 'Food',
          requestedAt: testDateTime,
          isOffer: false,
        );

        expect(request.actionText, 'Requesting');
      });
    });

    group('Resource request workflow', () {
      test('simulates request approval workflow', () {
        // Step 1: Create initial request
        var request = ResourceRequest(
          id: 'req-001',
          userId: 'requester-001',
          type: ResourceType.medical,
          itemName: 'First Aid Kit',
          quantity: '5',
          description: 'Urgent need',
          requestedAt: testDateTime,
        );

        expect(request.status, RequestStatus.pending);

        // Step 2: Approve request
        request = request.copyWith(
          status: RequestStatus.approved,
          responderId: 'coordinator-001',
          updatedAt: DateTime.now(),
        );

        expect(request.status, RequestStatus.approved);
        expect(request.responderId, 'coordinator-001');

        // Step 3: Mark as fulfilled
        request = request.copyWith(
          status: RequestStatus.fulfilled,
          notes: 'Delivered to requester',
          updatedAt: DateTime.now(),
        );

        expect(request.status, RequestStatus.fulfilled);
        expect(request.notes, 'Delivered to requester');
      });

      test('simulates request rejection workflow', () {
        var request = ResourceRequest(
          id: 'req-002',
          userId: 'requester-002',
          type: ResourceType.shelter,
          itemName: 'Private Room',
          description: 'Need private accommodation',
          requestedAt: testDateTime,
        );

        expect(request.status, RequestStatus.pending);

        request = request.copyWith(
          status: RequestStatus.rejected,
          responderId: 'coordinator-002',
          notes: 'No private rooms available, shared shelter offered instead',
          updatedAt: DateTime.now(),
        );

        expect(request.status, RequestStatus.rejected);
        expect(request.notes, contains('No private rooms available'));
      });
    });

    group('Different resource types', () {
      test('creates medical resource request', () {
        final request = ResourceRequest(
          id: 'med-001',
          userId: 'user-001',
          type: ResourceType.medical,
          itemName: 'Insulin',
          quantity: '10 units',
          description: 'Diabetic patient needs insulin',
          requestedAt: testDateTime,
        );

        expect(request.type, ResourceType.medical);
        expect(request.type.displayName, 'Medical');
        expect(request.type.icon, Icons.medical_services);
      });

      test('creates shelter resource offer', () {
        final offer = ResourceRequest(
          id: 'shelter-001',
          userId: 'user-002',
          type: ResourceType.shelter,
          itemName: 'Emergency Shelter',
          quantity: '20 beds',
          description: 'Community center available for shelter',
          requestedAt: testDateTime,
          isOffer: true,
        );

        expect(offer.type, ResourceType.shelter);
        expect(offer.type.displayName, 'Shelter');
        expect(offer.isOffer, true);
        expect(offer.actionText, 'Offering');
      });

      test('creates food resource request', () {
        final request = ResourceRequest(
          id: 'food-001',
          userId: 'user-003',
          type: ResourceType.food,
          itemName: 'Hot Meals',
          quantity: '50 servings',
          description: 'Need hot meals for evacuees',
          requestedAt: testDateTime,
        );

        expect(request.type, ResourceType.food);
        expect(request.type.displayName, 'Food');
        expect(request.type.icon, Icons.restaurant);
      });
    });
  });
}
