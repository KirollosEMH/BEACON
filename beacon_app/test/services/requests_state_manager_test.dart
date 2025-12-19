import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/services/requests_state_manager.dart';
import 'package:beacon_app/database/models/resource_request.dart';

void main() {
  group('RequestsStateManager Tests', () {
    late RequestsStateManager manager;

    setUp(() {
      manager = RequestsStateManager();
    });

    test('Service is singleton', () {
      final instance1 = RequestsStateManager();
      final instance2 = RequestsStateManager();
      expect(instance1, same(instance2));
    });

    test('Initial requests is a list', () {
      final requests = manager.requests;
      expect(requests, isA<List<ResourceRequest>>());
    });

    test('Initialize with requests', () {
      final requests = [
        ResourceRequest(
          id: '1',
          userId: 'user1',
          type: ResourceType.food,
          itemName: 'Water',
          status: RequestStatus.pending,
          requestedAt: DateTime.now(),
        ),
      ];

      manager.initializeRequests(requests);
      expect(manager.requests.length, equals(1));
    });

    test('Add request', () {
      final request = ResourceRequest(
        id: '1',
        userId: 'user1',
        type: ResourceType.food,
        itemName: 'Water',
        status: RequestStatus.pending,
        requestedAt: DateTime.now(),
      );

      manager.addRequest(request);
      expect(manager.requests.length, greaterThan(0));
    });

    test('Update request', () {
      final request = ResourceRequest(
        id: '1',
        userId: 'user1',
        type: ResourceType.food,
        itemName: 'Water',
        status: RequestStatus.pending,
        requestedAt: DateTime.now(),
      );

      manager.addRequest(request);
      
      final updatedRequest = request.copyWith(
        status: RequestStatus.fulfilled,
      );
      
      manager.updateRequest('1', updatedRequest);
      expect(manager.requests.first.status, equals(RequestStatus.fulfilled));
    });

    test('Remove request', () {
      final request = ResourceRequest(
        id: '1',
        userId: 'user1',
        type: ResourceType.food,
        itemName: 'Water',
        status: RequestStatus.pending,
        requestedAt: DateTime.now(),
      );

      manager.addRequest(request);
      final initialLength = manager.requests.length;
      
      manager.removeRequest('1');
      expect(manager.requests.length, lessThan(initialLength));
    });

    test('Set requests replaces all', () {
      final requests = [
        ResourceRequest(
          id: '1',
          userId: 'user1',
          type: ResourceType.food,
          itemName: 'Water',
          status: RequestStatus.pending,
          requestedAt: DateTime.now(),
        ),
        ResourceRequest(
          id: '2',
          userId: 'user2',
          type: ResourceType.medical,
          itemName: 'Bandages',
          status: RequestStatus.pending,
          requestedAt: DateTime.now(),
        ),
      ];

      manager.setRequests(requests);
      expect(manager.requests.length, equals(2));
    });

    test('Update request status', () {
      final request = ResourceRequest(
        id: '1',
        userId: 'user1',
        type: ResourceType.food,
        itemName: 'Water',
        status: RequestStatus.pending,
        requestedAt: DateTime.now(),
      );

      manager.addRequest(request);
      
      manager.updateRequestStatus(
        requestId: '1',
        newStatus: RequestStatus.approved,
        notes: 'Working on it',
      );
      
      expect(manager.requests.first.status, equals(RequestStatus.approved));
    });

    test('Requests stream emits updates', () async {
      final request = ResourceRequest(
        id: '1',
        userId: 'user1',
        type: ResourceType.food,
        itemName: 'Water',
        status: RequestStatus.pending,
        requestedAt: DateTime.now(),
      );

      expectLater(
        manager.requestsStream,
        emits(isA<List<ResourceRequest>>()),
      );

      manager.addRequest(request);
    });
  });
}
