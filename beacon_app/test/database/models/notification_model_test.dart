import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/database/models/notification_model.dart';

void main() {
  group('NotificationModel', () {
    group('Constructor', () {
      test('creates NotificationModel with required fields', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Test Title',
          message: 'Test Message',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'info',
        );

        expect(notification.id, '1');
        expect(notification.title, 'Test Title');
        expect(notification.message, 'Test Message');
        expect(notification.timestamp, '2025-12-20T10:00:00.000Z');
        expect(notification.type, 'info');
        expect(notification.isRead, 0);
      });

      test('creates NotificationModel with isRead specified', () {
        final notification = NotificationModel(
          id: '2',
          title: 'Read Notification',
          message: 'Already read',
          timestamp: '2025-12-20T11:00:00.000Z',
          type: 'alert',
          isRead: 1,
        );

        expect(notification.isRead, 1);
      });
    });

    group('toMap', () {
      test('converts NotificationModel to Map correctly', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Test Title',
          message: 'Test Message',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'emergency',
          isRead: 0,
        );

        final map = notification.toMap();

        expect(map['id'], '1');
        expect(map['title'], 'Test Title');
        expect(map['message'], 'Test Message');
        expect(map['timestamp'], '2025-12-20T10:00:00.000Z');
        expect(map['type'], 'emergency');
        expect(map['isRead'], 0);
      });
    });

    group('fromMap', () {
      test('creates NotificationModel from Map correctly', () {
        final map = {
          'id': '1',
          'title': 'Test Title',
          'message': 'Test Message',
          'timestamp': '2025-12-20T10:00:00.000Z',
          'type': 'info',
          'isRead': 1,
        };

        final notification = NotificationModel.fromMap(map);

        expect(notification.id, '1');
        expect(notification.title, 'Test Title');
        expect(notification.message, 'Test Message');
        expect(notification.timestamp, '2025-12-20T10:00:00.000Z');
        expect(notification.type, 'info');
        expect(notification.isRead, 1);
      });
    });

    group('copyWith', () {
      test('creates copy with updated title', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Original Title',
          message: 'Test Message',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'info',
        );

        final updated = notification.copyWith(title: 'Updated Title');

        expect(updated.title, 'Updated Title');
        expect(updated.id, '1');
        expect(updated.message, 'Test Message');
      });

      test('creates copy with isRead updated', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Test',
          message: 'Test',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'info',
          isRead: 0,
        );

        final updated = notification.copyWith(isRead: 1);

        expect(updated.isRead, 1);
      });

      test('creates identical copy when no parameters provided', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Test',
          message: 'Test',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'info',
        );

        final copy = notification.copyWith();

        expect(copy.id, notification.id);
        expect(copy.title, notification.title);
        expect(copy.type, notification.type);
      });
    });

    group('notificationType getter', () {
      test('returns NotificationType.emergency for emergency type', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Emergency',
          message: 'Emergency!',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'emergency',
        );

        expect(notification.notificationType, NotificationType.emergency);
      });

      test('returns NotificationType.alert for alert type', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Alert',
          message: 'Alert!',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'alert',
        );

        expect(notification.notificationType, NotificationType.alert);
      });

      test('returns NotificationType.info for info type', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Info',
          message: 'Info',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'info',
        );

        expect(notification.notificationType, NotificationType.info);
      });

      test('returns NotificationType.device for device type', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Device',
          message: 'Device connected',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'device',
        );

        expect(notification.notificationType, NotificationType.device);
      });

      test('returns NotificationType.info for unknown type', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Unknown',
          message: 'Unknown type',
          timestamp: '2025-12-20T10:00:00.000Z',
          type: 'unknown',
        );

        expect(notification.notificationType, NotificationType.info);
      });
    });

    group('dateTime getter', () {
      test('parses timestamp string to DateTime correctly', () {
        final notification = NotificationModel(
          id: '1',
          title: 'Test',
          message: 'Test',
          timestamp: '2025-12-20T10:30:00.000Z',
          type: 'info',
        );

        final dateTime = notification.dateTime;

        expect(dateTime.year, 2025);
        expect(dateTime.month, 12);
        expect(dateTime.day, 20);
        expect(dateTime.hour, 10);
        expect(dateTime.minute, 30);
      });
    });

    group('Round trip (toMap -> fromMap)', () {
      test('preserves all data through serialization', () {
        final original = NotificationModel(
          id: 'test-id-123',
          title: 'Test Notification',
          message: 'This is a test message',
          timestamp: '2025-12-20T15:45:30.000Z',
          type: 'alert',
          isRead: 1,
        );

        final map = original.toMap();
        final restored = NotificationModel.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.title, original.title);
        expect(restored.message, original.message);
        expect(restored.timestamp, original.timestamp);
        expect(restored.type, original.type);
        expect(restored.isRead, original.isRead);
      });
    });
  });

  group('NotificationType enum', () {
    test('has all expected values', () {
      expect(NotificationType.values.length, 4);
      expect(NotificationType.values.contains(NotificationType.emergency), true);
      expect(NotificationType.values.contains(NotificationType.alert), true);
      expect(NotificationType.values.contains(NotificationType.info), true);
      expect(NotificationType.values.contains(NotificationType.device), true);
    });
  });

  group('NotificationTypeExtension', () {
    group('icon', () {
      test('returns correct icon for emergency', () {
        expect(NotificationType.emergency.icon, Icons.emergency);
      });

      test('returns correct icon for alert', () {
        expect(NotificationType.alert.icon, Icons.warning_amber_rounded);
      });

      test('returns correct icon for info', () {
        expect(NotificationType.info.icon, Icons.info_outline);
      });

      test('returns correct icon for device', () {
        expect(NotificationType.device.icon, Icons.devices);
      });
    });

    group('color', () {
      test('returns red color for emergency', () {
        expect(NotificationType.emergency.color, const Color(0xFFF44336));
      });

      test('returns orange color for alert', () {
        expect(NotificationType.alert.color, const Color(0xFFFF9800));
      });

      test('returns blue color for info', () {
        expect(NotificationType.info.color, const Color(0xFF2196F3));
      });

      test('returns green color for device', () {
        expect(NotificationType.device.color, const Color(0xFF4CAF50));
      });
    });

    group('value', () {
      test('returns string value for each type', () {
        expect(NotificationType.emergency.value, 'emergency');
        expect(NotificationType.alert.value, 'alert');
        expect(NotificationType.info.value, 'info');
        expect(NotificationType.device.value, 'device');
      });
    });
  });
}
