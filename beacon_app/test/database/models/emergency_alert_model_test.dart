import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/database/models/emergency_alert_model.dart';

void main() {
  group('EmergencyAlertModel', () {
    final testDateTime = DateTime(2025, 12, 20, 14, 30, 0);

    group('Constructor', () {
      test('creates EmergencyAlertModel with required fields', () {
        final alert = EmergencyAlertModel(
          alertType: 'sos',
          message: 'Help needed!',
          senderName: 'John Doe',
          timestamp: testDateTime,
        );

        expect(alert.alertType, 'sos');
        expect(alert.message, 'Help needed!');
        expect(alert.senderName, 'John Doe');
        expect(alert.timestamp, testDateTime);
        expect(alert.acknowledged, false);
        expect(alert.id, isNull);
        expect(alert.senderPhone, isNull);
        expect(alert.latitude, isNull);
        expect(alert.longitude, isNull);
        expect(alert.roomId, isNull);
      });

      test('creates EmergencyAlertModel with all fields', () {
        final alert = EmergencyAlertModel(
          id: 1,
          alertType: 'medical',
          message: 'Medical emergency!',
          senderName: 'Jane Smith',
          senderPhone: '+1234567890',
          latitude: 37.7749,
          longitude: -122.4194,
          roomId: 'room-123',
          timestamp: testDateTime,
          acknowledged: true,
        );

        expect(alert.id, 1);
        expect(alert.alertType, 'medical');
        expect(alert.senderPhone, '+1234567890');
        expect(alert.latitude, 37.7749);
        expect(alert.longitude, -122.4194);
        expect(alert.roomId, 'room-123');
        expect(alert.acknowledged, true);
      });
    });

    group('toMap', () {
      test('converts EmergencyAlertModel to Map correctly', () {
        final alert = EmergencyAlertModel(
          id: 1,
          alertType: 'fire',
          message: 'Fire in building!',
          senderName: 'Fire Watcher',
          senderPhone: '+9999999999',
          latitude: 40.7128,
          longitude: -74.0060,
          roomId: 'room-emergency',
          timestamp: testDateTime,
          acknowledged: false,
        );

        final map = alert.toMap();

        expect(map['id'], 1);
        expect(map['alertType'], 'fire');
        expect(map['message'], 'Fire in building!');
        expect(map['senderName'], 'Fire Watcher');
        expect(map['senderPhone'], '+9999999999');
        expect(map['latitude'], 40.7128);
        expect(map['longitude'], -74.0060);
        expect(map['roomId'], 'room-emergency');
        expect(map['timestamp'], testDateTime.toIso8601String());
        expect(map['acknowledged'], 0); // boolean to int
      });

      test('converts acknowledged boolean to integer', () {
        final acknowledgedAlert = EmergencyAlertModel(
          alertType: 'sos',
          message: 'Help',
          senderName: 'User',
          timestamp: testDateTime,
          acknowledged: true,
        );

        final unacknowledgedAlert = EmergencyAlertModel(
          alertType: 'sos',
          message: 'Help',
          senderName: 'User',
          timestamp: testDateTime,
          acknowledged: false,
        );

        expect(acknowledgedAlert.toMap()['acknowledged'], 1);
        expect(unacknowledgedAlert.toMap()['acknowledged'], 0);
      });
    });

    group('fromMap', () {
      test('creates EmergencyAlertModel from Map correctly', () {
        final map = {
          'id': 1,
          'alertType': 'security',
          'message': 'Security breach!',
          'senderName': 'Security Guard',
          'senderPhone': '+1234567890',
          'latitude': 51.5074,
          'longitude': -0.1278,
          'roomId': 'room-security',
          'timestamp': '2025-12-20T14:30:00.000',
          'acknowledged': 1,
        };

        final alert = EmergencyAlertModel.fromMap(map);

        expect(alert.id, 1);
        expect(alert.alertType, 'security');
        expect(alert.message, 'Security breach!');
        expect(alert.senderName, 'Security Guard');
        expect(alert.senderPhone, '+1234567890');
        expect(alert.latitude, 51.5074);
        expect(alert.longitude, -0.1278);
        expect(alert.roomId, 'room-security');
        expect(alert.acknowledged, true);
      });

      test('handles integer boolean conversion for acknowledged', () {
        final map1 = {
          'id': 1,
          'alertType': 'sos',
          'message': 'Test',
          'senderName': 'User',
          'senderPhone': null,
          'latitude': null,
          'longitude': null,
          'roomId': null,
          'timestamp': '2025-12-20T14:30:00.000',
          'acknowledged': 1,
        };

        final map0 = {
          'id': 2,
          'alertType': 'sos',
          'message': 'Test',
          'senderName': 'User',
          'senderPhone': null,
          'latitude': null,
          'longitude': null,
          'roomId': null,
          'timestamp': '2025-12-20T14:30:00.000',
          'acknowledged': 0,
        };

        final mapNull = {
          'id': 3,
          'alertType': 'sos',
          'message': 'Test',
          'senderName': 'User',
          'senderPhone': null,
          'latitude': null,
          'longitude': null,
          'roomId': null,
          'timestamp': '2025-12-20T14:30:00.000',
          'acknowledged': null,
        };

        expect(EmergencyAlertModel.fromMap(map1).acknowledged, true);
        expect(EmergencyAlertModel.fromMap(map0).acknowledged, false);
        expect(EmergencyAlertModel.fromMap(mapNull).acknowledged, false);
      });

      test('parses timestamp string to DateTime', () {
        final map = {
          'id': 1,
          'alertType': 'sos',
          'message': 'Test',
          'senderName': 'User',
          'senderPhone': null,
          'latitude': null,
          'longitude': null,
          'roomId': null,
          'timestamp': '2025-12-20T14:30:45.000',
          'acknowledged': 0,
        };

        final alert = EmergencyAlertModel.fromMap(map);

        expect(alert.timestamp.year, 2025);
        expect(alert.timestamp.month, 12);
        expect(alert.timestamp.day, 20);
        expect(alert.timestamp.hour, 14);
        expect(alert.timestamp.minute, 30);
        expect(alert.timestamp.second, 45);
      });
    });

    group('copyWith', () {
      test('creates copy with updated acknowledged status', () {
        final original = EmergencyAlertModel(
          id: 1,
          alertType: 'sos',
          message: 'Help!',
          senderName: 'User',
          timestamp: testDateTime,
          acknowledged: false,
        );

        final updated = original.copyWith(acknowledged: true);

        expect(updated.acknowledged, true);
        expect(updated.id, original.id);
        expect(updated.alertType, original.alertType);
        expect(updated.message, original.message);
      });

      test('creates copy with updated location', () {
        final original = EmergencyAlertModel(
          alertType: 'medical',
          message: 'Need doctor',
          senderName: 'User',
          timestamp: testDateTime,
        );

        final updated = original.copyWith(
          latitude: 35.6762,
          longitude: 139.6503,
        );

        expect(updated.latitude, 35.6762);
        expect(updated.longitude, 139.6503);
        expect(updated.message, original.message);
      });

      test('creates identical copy when no parameters provided', () {
        final original = EmergencyAlertModel(
          id: 1,
          alertType: 'fire',
          message: 'Fire!',
          senderName: 'User',
          senderPhone: '+1234567890',
          latitude: 40.0,
          longitude: -74.0,
          roomId: 'room-1',
          timestamp: testDateTime,
          acknowledged: true,
        );

        final copy = original.copyWith();

        expect(copy.id, original.id);
        expect(copy.alertType, original.alertType);
        expect(copy.message, original.message);
        expect(copy.senderName, original.senderName);
        expect(copy.senderPhone, original.senderPhone);
        expect(copy.latitude, original.latitude);
        expect(copy.longitude, original.longitude);
        expect(copy.roomId, original.roomId);
        expect(copy.timestamp, original.timestamp);
        expect(copy.acknowledged, original.acknowledged);
      });
    });

    group('Alert types', () {
      test('supports sos alert type', () {
        final alert = EmergencyAlertModel(
          alertType: 'sos',
          message: 'SOS!',
          senderName: 'User',
          timestamp: testDateTime,
        );
        expect(alert.alertType, 'sos');
      });

      test('supports fire alert type', () {
        final alert = EmergencyAlertModel(
          alertType: 'fire',
          message: 'Fire!',
          senderName: 'User',
          timestamp: testDateTime,
        );
        expect(alert.alertType, 'fire');
      });

      test('supports medical alert type', () {
        final alert = EmergencyAlertModel(
          alertType: 'medical',
          message: 'Medical emergency!',
          senderName: 'User',
          timestamp: testDateTime,
        );
        expect(alert.alertType, 'medical');
      });

      test('supports security alert type', () {
        final alert = EmergencyAlertModel(
          alertType: 'security',
          message: 'Security threat!',
          senderName: 'User',
          timestamp: testDateTime,
        );
        expect(alert.alertType, 'security');
      });
    });

    group('Round trip (toMap -> fromMap)', () {
      test('preserves all data through serialization', () {
        final original = EmergencyAlertModel(
          id: 42,
          alertType: 'medical',
          message: 'Heart attack victim at coordinates',
          senderName: 'First Responder',
          senderPhone: '+1112223333',
          latitude: 34.0522,
          longitude: -118.2437,
          roomId: 'room-medical-123',
          timestamp: testDateTime,
          acknowledged: true,
        );

        final map = original.toMap();
        final restored = EmergencyAlertModel.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.alertType, original.alertType);
        expect(restored.message, original.message);
        expect(restored.senderName, original.senderName);
        expect(restored.senderPhone, original.senderPhone);
        expect(restored.latitude, original.latitude);
        expect(restored.longitude, original.longitude);
        expect(restored.roomId, original.roomId);
        expect(restored.timestamp.toIso8601String(), original.timestamp.toIso8601String());
        expect(restored.acknowledged, original.acknowledged);
      });
    });
  });
}
