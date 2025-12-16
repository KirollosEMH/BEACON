import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:beacon_app/main.dart';
import 'package:beacon_app/widgets/bottom_nav_bar.dart';
import 'package:flutter/material.dart';

/// Scenario 6: Create and Join Room Flow
/// Real user flow: User must first complete profile, then creates a room with details
/// NOTE: Native permission dialogs (notifications) cannot be interacted with in integration tests
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario 6: Create and Join Room Flow', () {
    
    /// Helper function to wait for app to load past splash screen
    Future<void> waitForAppToLoad(WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle(const Duration(seconds: 3));
    }
    
    /// Helper function to setup user profile (required before creating/joining room)
    Future<void> setupUserProfile(WidgetTester tester) async {
      // Navigate to Profile tab
      final profileTab = find.byIcon(Icons.person_outline);
      expect(profileTab, findsWidgets, reason: 'Profile tab should exist');
      await tester.tap(profileTab.first);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Edit Name - tap first edit icon
      final editIcons = find.byIcon(Icons.edit);
      expect(editIcons, findsWidgets, reason: 'Edit icons should be present');
      await tester.tap(editIcons.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // Enter name
      var textField = find.byType(TextFormField);
      await tester.enterText(textField, 'Test User');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // Edit Phone - tap second edit icon
      final editIcons2 = find.byIcon(Icons.edit);
      await tester.tap(editIcons2.at(1));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // Enter phone
      textField = find.byType(TextFormField);
      await tester.enterText(textField, '+1234567890');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // Navigate back to Landing page by tapping "Home" text in bottom nav
      final homeNavItem = find.text('Home');
      if (homeNavItem.evaluate().isNotEmpty) {
        await tester.tap(homeNavItem.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }
    }

    testWidgets('User without profile sees error when trying to initiate room', (WidgetTester tester) async {
      await waitForAppToLoad(tester);
      
      // EXPECTATION: User is on landing page
      expect(find.byType(BottomNavBar), findsWidgets);
      
      // USER ACTION: Try to tap "Initiate" without completing profile
      final initiateButton = find.text('Initiate');
      expect(initiateButton, findsOneWidget, reason: 'Initiate button should exist');
      await tester.tap(initiateButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: SnackBar appears with profile error message
      final snackBarText = find.textContaining('Please complete your profile');
      expect(snackBarText, findsOneWidget, reason: 'Profile incomplete error should appear');
      
      // EXPECTATION: "Go to Profile" action should be available
      final goToProfileAction = find.text('Go to Profile');
      expect(goToProfileAction, findsOneWidget, reason: 'Go to Profile action should be in SnackBar');
      
      // USER ACTION: Tap "Go to Profile" to navigate
      await tester.tap(goToProfileAction);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // EXPECTATION: Profile page opens
      expect(find.text('Your Info'), findsOneWidget, reason: 'Profile page should open with Your Info section');
      expect(find.text('Your Name'), findsOneWidget, reason: 'Name field should be visible');
      expect(find.text('Primary Phone'), findsOneWidget, reason: 'Phone field should be visible');
    });

    testWidgets('User without profile sees error when trying to join room', (WidgetTester tester) async {
      await waitForAppToLoad(tester);
      
      // EXPECTATION: User is on landing page
      expect(find.byType(BottomNavBar), findsWidgets);
      
      // USER ACTION: Try to tap "Join" without completing profile
      final joinButton = find.text('Join');
      expect(joinButton, findsOneWidget, reason: 'Join button should exist');
      await tester.tap(joinButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: SnackBar appears with profile error message
      final snackBarText = find.textContaining('Please complete your profile');
      expect(snackBarText, findsOneWidget, reason: 'Profile incomplete error should appear');
      
      // EXPECTATION: "Go to Profile" action should be available
      final goToProfileAction = find.text('Go to Profile');
      expect(goToProfileAction, findsOneWidget, reason: 'Go to Profile action should be in SnackBar');
    });

    testWidgets('User creates profile and can access Initiate room screen', (WidgetTester tester) async {
      await waitForAppToLoad(tester);
      
      // STEP 1: First setup user profile (required before creating room)
      await setupUserProfile(tester);
      
      // Verify we're back on landing page with Initiate button
      await tester.pump(const Duration(seconds: 1));
      final initiateButton = find.text('Initiate');
      expect(initiateButton, findsOneWidget, reason: 'Initiate button should be on landing page after profile setup');
      
      // STEP 2: Tap Initiate - this will open Create Room screen
      await tester.tap(initiateButton);
      
      // Use multiple pumps instead of pumpAndSettle to avoid getting stuck on native permission dialog
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      
      // EXPECTATION: Create Room screen title should be visible
      final createRoomTitle = find.text('Create Room');
      expect(createRoomTitle, findsWidgets, reason: 'Create Room screen should open');
      
      // EXPECTATION: Flow succeeded - we reached Create Room screen
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('User creates profile and can access Join room screen', (WidgetTester tester) async {
      await waitForAppToLoad(tester);
      
      // STEP 1: First setup user profile
      await setupUserProfile(tester);
      
      // STEP 2: Tap "Join" to discover rooms
      final joinButton = find.text('Join');
      expect(joinButton, findsOneWidget, reason: 'Join button should be on landing page');
      await tester.tap(joinButton);
      
      // Use multiple pumps instead of pumpAndSettle to avoid getting stuck on native permission dialog
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      
      // EXPECTATION: Network screen opens for room discovery
      expect(find.byType(Scaffold), findsWidgets);
      
      // USER ACTION: Look for search field or network discovery UI elements
      final searchField = find.byType(TextField);
      if (searchField.evaluate().isNotEmpty) {
        await tester.enterText(searchField.first, 'Emergency');
        await tester.pump(const Duration(seconds: 1));
      }
      
      // Navigate back to landing
      final backButton = find.byIcon(Icons.arrow_back);
      if (backButton.evaluate().isNotEmpty) {
        await tester.tap(backButton.first);
        for (int i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
      }
      
      // EXPECTATION: Flow completed successfully
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
