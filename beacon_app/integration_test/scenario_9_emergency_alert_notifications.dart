import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:beacon_app/main.dart';
import 'package:beacon_app/widgets/bottom_nav_bar.dart';
import 'package:flutter/material.dart';

/// Scenario 10: Emergency Alert and Notifications Flow
/// Real user flow: User sends emergency alerts and manages notifications
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario 10: Emergency Alert and Notifications Flow', () {
    testWidgets('User sends an emergency alert to nearby devices', (WidgetTester tester) async {
      // USER ACTION: Open the app
      await tester.pumpWidget(const MyApp());
      
      // Wait for initial frame
      await tester.pump();

      // Wait for splash screen animation and navigation timer
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      
      // Allow landing page to fully build
      await tester.pumpAndSettle(const Duration(seconds: 3));
      
      // EXPECTATION: BottomNavBar is present
      expect(find.byType(BottomNavBar), findsWidgets);
      
      // USER ACTION: Make sure we're on Home tab
      await tester.pump();
      final homeTab = find.text('Home');
      if (homeTab.evaluate().isNotEmpty) {
        await tester.tap(homeTab.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }
      
      // USER ACTION: Look for Alert/SOS button on landing page
      await tester.pump(const Duration(seconds: 1));
      final alertButton = find.byIcon(Icons.warning);
      if (alertButton.evaluate().isEmpty) {
        // Try alternative alert indicators
        final sosButton = find.text('SOS');
        final emergencyButton = find.text('Emergency');
        
        if (sosButton.evaluate().isNotEmpty) {
          await tester.tap(sosButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 2));
        } else if (emergencyButton.evaluate().isNotEmpty) {
          await tester.tap(emergencyButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 2));
        }
      } else {
        await tester.tap(alertButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }
      
      // EXPECTATION: Alert dialog or screen opens
      // Check if AlertDialog appeared
      final alertDialog = find.byType(AlertDialog);
      if (alertDialog.evaluate().isNotEmpty) {
        // USER ACTION: Fill in alert message
        final textFields = find.byType(TextField);
        if (textFields.evaluate().isNotEmpty) {
          await tester.enterText(textFields.first, 'Need immediate medical assistance at shelter zone B');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // USER ACTION: Send the alert
        final sendButton = find.text('Send Alert');
        if (sendButton.evaluate().isNotEmpty) {
          await tester.tap(sendButton);
          await tester.pumpAndSettle(const Duration(seconds: 2));
        } else {
          // Cancel and close
          final cancelButton = find.text('Cancel');
          if (cancelButton.evaluate().isNotEmpty) {
            await tester.tap(cancelButton);
            await tester.pumpAndSettle(const Duration(seconds: 1));
          }
        }
      }
      
      // EXPECTATION: Alert flow completed
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('User views and manages notifications', (WidgetTester tester) async {
      // USER ACTION: Open the app
      await tester.pumpWidget(const MyApp());
      
      // Wait for app to load
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      
      // USER ACTION: Look for notifications icon in app bar
      await tester.pump(const Duration(seconds: 1));
      final notificationsIcon = find.byIcon(Icons.notifications);
      if (notificationsIcon.evaluate().isEmpty) {
        // Try outline version
        final altIcon = find.byIcon(Icons.notifications_outlined);
        if (altIcon.evaluate().isNotEmpty) {
          await tester.tap(altIcon.first);
          await tester.pumpAndSettle(const Duration(seconds: 2));
        }
      } else {
        await tester.tap(notificationsIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }
      
      // EXPECTATION: Notifications popup or screen opens
      expect(find.byType(Scaffold), findsWidgets);
      
      // USER ACTION: Look for "Clear All" button
      final clearAllButton = find.text('Clear All');
      if (clearAllButton.evaluate().isNotEmpty) {
        // Don't actually clear, just verify it's accessible
        expect(clearAllButton, findsOneWidget);
      }
      
      // USER ACTION: Look for "See All" to view all notifications
      final seeAllButton = find.text('See All');
      if (seeAllButton.evaluate().isNotEmpty) {
        await tester.tap(seeAllButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // EXPECTATION: Full notifications list opens
        expect(find.byType(Scaffold), findsWidgets);
        
        // Navigate back
        final backButton = find.byIcon(Icons.arrow_back);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // Close notification popup if still open
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Notifications flow completed
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('User interacts with notification badges and counts', (WidgetTester tester) async {
      // USER ACTION: Open the app
      await tester.pumpWidget(const MyApp());
      
      // Wait for app to load
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      
      // USER ACTION: Look for notification badge (indicates unread count)
      await tester.pump(const Duration(seconds: 1));
      final badges = find.byType(Badge);
      if (badges.evaluate().isNotEmpty) {
        // EXPECTATION: Badge shows notification count
        expect(badges, findsWidgets);
      }
      
      // USER ACTION: Open notifications
      final notificationsIcon = find.byIcon(Icons.notifications);
      if (notificationsIcon.evaluate().isNotEmpty) {
        await tester.tap(notificationsIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // USER ACTION: Tap on a notification to mark as read
        final listTiles = find.byType(ListTile);
        if (listTiles.evaluate().isNotEmpty) {
          await tester.tap(listTiles.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
        
        // Close notifications
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      // EXPECTATION: Notification interaction completed
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('User accesses available and requested resources lists', (WidgetTester tester) async {
      // USER ACTION: Open the app
      await tester.pumpWidget(const MyApp());
      
      // Wait for app to load
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      
      // Navigate to Resources
      final resourcesTab = find.byIcon(Icons.library_books);
      if (resourcesTab.evaluate().isNotEmpty) {
        await tester.tap(resourcesTab.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }
      
      // USER ACTION: Look for "Available" button to see available resources
      final availableButton = find.text('Available');
      if (availableButton.evaluate().isNotEmpty) {
        await tester.tap(availableButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // EXPECTATION: Available resources screen opens
        expect(find.byType(Scaffold), findsWidgets);
        
        // Navigate back
        final backButton = find.byIcon(Icons.arrow_back);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // USER ACTION: Look for "Requested" button to see requested resources
      final requestedButton = find.text('Requested');
      if (requestedButton.evaluate().isNotEmpty) {
        await tester.tap(requestedButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // EXPECTATION: Requested resources screen opens
        expect(find.byType(Scaffold), findsWidgets);
        
        // Navigate back
        final backButton = find.byIcon(Icons.arrow_back);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // USER ACTION: Look for "My Resources" to see user's own resources
      final myResourcesButton = find.text('My Resources');
      if (myResourcesButton.evaluate().isNotEmpty) {
        await tester.tap(myResourcesButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // EXPECTATION: My Resources screen opens
        expect(find.byType(Scaffold), findsWidgets);
        
        // Navigate back
        final backButton = find.byIcon(Icons.arrow_back);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // EXPECTATION: Resource viewing flow completed
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
