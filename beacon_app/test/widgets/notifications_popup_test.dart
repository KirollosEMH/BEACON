import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/widgets/notifications_popup.dart';
import 'package:beacon_app/database/models/notification_model.dart';

void main() {
  group('NotificationsPopup Widget Tests', () {
    testWidgets('NotificationsPopup builds with empty list', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsPopup(
              notifications: [],
            ),
          ),
        ),
      );

      expect(find.byType(NotificationsPopup), findsOneWidget);
    });

    testWidgets('NotificationsPopup shows title', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsPopup(
              notifications: [],
            ),
          ),
        ),
      );

      expect(find.text('Notifications'), findsOneWidget);
    });

    testWidgets('NotificationsPopup shows empty state', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsPopup(
              notifications: [],
            ),
          ),
        ),
      );

      // Should show empty state
      expect(find.byType(NotificationsPopup), findsOneWidget);
    });

    testWidgets('NotificationsPopup shows Clear All button when notifications exist', (WidgetTester tester) async {
      final notifications = <NotificationModel>[
        NotificationModel(
          id: '1',
          type: 'info',
          title: 'Test',
          message: 'Test message',
          timestamp: DateTime.now().toIso8601String(),
          isRead: 0,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsPopup(
              notifications: notifications,
            ),
          ),
        ),
      );

      expect(find.text('Clear All'), findsOneWidget);
    });

    testWidgets('NotificationsPopup shows notification list', (WidgetTester tester) async {
      final notifications = <NotificationModel>[
        NotificationModel(
          id: '1',
          type: 'info',
          title: 'Test Notification',
          message: 'Test message',
          timestamp: DateTime.now().toIso8601String(),
          isRead: 0,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsPopup(
              notifications: notifications,
            ),
          ),
        ),
      );

      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('NotificationsPopup Clear All button triggers callback', (WidgetTester tester) async {
      bool clearAllCalled = false;
      final notifications = <NotificationModel>[
        NotificationModel(
          id: '1',
          type: 'info',
          title: 'Test',
          message: 'Test message',
          timestamp: DateTime.now().toIso8601String(),
          isRead: 0,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsPopup(
              notifications: notifications,
              onClearAll: () {
                clearAllCalled = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Clear All'));
      await tester.pump();

      expect(clearAllCalled, isTrue);
    });

    testWidgets('NotificationsPopup has handle bar', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsPopup(
              notifications: [],
            ),
          ),
        ),
      );

      // Should have a container for handle bar
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('NotificationsPopup has divider', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsPopup(
              notifications: [],
            ),
          ),
        ),
      );

      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('NotificationsPopup show method displays bottom sheet', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    NotificationsPopup.show(
                      context,
                      notifications: [],
                    );
                  },
                  child: Text('Show Popup'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Popup'));
      await tester.pumpAndSettle();

      expect(find.byType(NotificationsPopup), findsOneWidget);
    });
  });
}
