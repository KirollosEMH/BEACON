import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/services/local_notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalNotificationService Tests', () {
    test('Service is singleton', () {
      final instance1 = LocalNotificationService();
      final instance2 = LocalNotificationService();
      expect(instance1, same(instance2));
    });
    
  });
}
