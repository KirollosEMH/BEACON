import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:beacon_app/main.dart';
import 'package:beacon_app/widgets/bottom_nav_bar.dart';
import 'package:flutter/material.dart';

/// Scenario 5: Performance and Stress Testing
/// Real user flow: User rapidly navigates between screens and performs multiple actions
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario 5: Performance and Stability', () {
    testWidgets('User rapidly switches screens and app remains responsive', (WidgetTester tester) async {
      // USER ACTION: Open the app
      final startTime = DateTime.now();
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
      final loadTime = DateTime.now().difference(startTime).inSeconds;
      
      // EXPECTATION: App loads quickly
      expect(loadTime, lessThan(30), reason: 'App should load in under 30 seconds');
      expect(find.byType(BottomNavBar), findsWidgets, reason: 'BottomNavBar should be present on landing page');
      
      // USER ACTION: Rapidly switch between tabs multiple times
      for (int i = 0; i < 3; i++) {
        // Tap Resources tab (library_books icon)
        await tester.pump();
        final resourcesTab = find.byIcon(Icons.library_books);
        if (resourcesTab.evaluate().isNotEmpty) {
          await tester.tap(resourcesTab.first);
          await tester.pumpAndSettle(const Duration(seconds: 2));
        }
        
        // Tap Profile tab (person_outline icon)
        await tester.pump();
        final profileTab = find.byIcon(Icons.person_outline);
        if (profileTab.evaluate().isNotEmpty) {
          await tester.tap(profileTab.first);
          await tester.pumpAndSettle(const Duration(seconds: 2));
        }
        
        // Tap Home tab (tap Home text)
        await tester.pump();
        final homeTab = find.text('Home');
        if (homeTab.evaluate().isNotEmpty) {
          await tester.tap(homeTab.first);
          await tester.pumpAndSettle(const Duration(seconds: 2));
        }
        
        // EXPECTATION: App handles rapid navigation without crashing
        expect(find.byType(MaterialApp), findsOneWidget);
      }
      
      // USER ACTION: Scroll through content (if any scrollable widgets exist)
      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isNotEmpty) {
        await tester.drag(scrollables.first, Offset(0, -300));
        await tester.pump();
        await tester.pump(Duration(seconds: 1));
        await tester.drag(scrollables.first, Offset(0, 300));
        await tester.pump();
        await tester.pump(Duration(seconds: 1));
      }
      
      // USER ACTION: Open and close multiple dialogs/popups
      await tester.pump(Duration(seconds: 1));
      final appBar = find.byType(AppBar);
      if (appBar.evaluate().isNotEmpty) {
        // Try to interact with AppBar items
        final appBarButtons = find.descendant(
          of: appBar,
          matching: find.byType(IconButton),
        );
        if (appBarButtons.evaluate().isNotEmpty) {
          await tester.tap(appBarButtons.first);
          await tester.pump();
          await tester.pump(Duration(seconds: 1));
          
          // Close any opened popup
          final backButton = find.byIcon(Icons.arrow_back);
          if (backButton.evaluate().isNotEmpty) {
            await tester.tap(backButton);
            await tester.pump();
            await tester.pump(Duration(seconds: 1));
          }
        }
      }
      
      // EXPECTATION: After stress testing, app is still stable
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}
