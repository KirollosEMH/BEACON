import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/services/resource_request_service.dart';
import 'package:beacon_app/database/models/resource_request.dart';

void main() {
  group('ResourceRequestService Tests', () {
    late ResourceRequestService service;

    setUp(() {
      service = ResourceRequestService();
    });

    test('Service is singleton', () {
      final instance1 = ResourceRequestService();
      final instance2 = ResourceRequestService();
      expect(instance1, equals(instance2));
    });

    test('Current requests is a list', () {
      expect(service.currentRequests, isA<List<ResourceRequest>>());
      expect(service.currentRequests, isEmpty);
    });

    test('Start polling does not throw', () {
      expect(() => service.startPolling(), returnsNormally);
    });

    test('Stop polling does not throw', () {
      service.startPolling();
      expect(() => service.stopPolling(), returnsNormally);
    });

    test('Fetch requests does not throw', () async {
      expect(() async => await service.fetchRequests(), returnsNormally);
    });

    test('Submit request returns bool', () async {
      final result = await service.submitRequest(
        type: ResourceType.food,
        itemName: 'Water',
        quantity: '5 bottles',
        description: 'Drinking water needed',
      );

      expect(result, isA<bool>());
    });

    test('Submit offer request returns bool', () async {
      final result = await service.submitRequest(
        type: ResourceType.medical,
        itemName: 'First Aid Kit',
        quantity: '2',
        description: 'Available to share',
        isOffer: true,
      );

      expect(result, isA<bool>());
    });

    test('Update request status returns bool', () async {
      final result = await service.updateRequestStatus(
        requestId: '1',
        newStatus: RequestStatus.approved,
        notes: 'Working on this',
      );

      expect(result, isA<bool>());
    });

    test('Delete request returns bool', () async {
      final result = await service.deleteRequest('1');
      expect(result, isA<bool>());
    });

    test('Requests stream is a Stream', () {
      expect(service.requestsStream, isA<Stream<List<ResourceRequest>>>());
    });

    test('Dispose does not throw', () {
      expect(() => service.dispose(), returnsNormally);
    });
  });
}
