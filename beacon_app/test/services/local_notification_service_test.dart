import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/services/local_notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalNotificationService Tests', () {
    late LocalNotificationService service;

    setUp(() {
      service = LocalNotificationService();
    });

    test('Service is singleton', () {
      final instance1 = LocalNotificationService();
      final instance2 = LocalNotificationService();
      expect(instance1, same(instance2));
    });

    test('Initialize does not throw', () async {
      expect(() async => await service.initialize(), returnsNormally);
    });

    test('Show message notification does not throw', () async {
      await service.initialize();
      
      expect(() async => await service.showMessageNotification(
        senderName: 'Test User',
        message: 'Test Message',
        roomName: 'Test Room',
      ), returnsNormally);
    });

    test('Request permissions does not throw', () async {
      await service.initialize();
      
      expect(() async => await service.requestPermissions(), returnsNormally);
    });
  });
}
