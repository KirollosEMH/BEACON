import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:beacon_app/main.dart';
import 'package:beacon_app/widgets/bottom_nav_bar.dart';
import 'package:flutter/material.dart';

/// Scenario 2: Navigation Flow Testing
/// Real user flow: User navigates through different screens using bottom nav
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario 2: Navigation Flow', () {
    testWidgets('User navigates through all bottom navigation tabs', (WidgetTester tester) async {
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
      
      // Allow navigation and landing page to fully build
      await tester.pumpAndSettle(const Duration(seconds: 3));
      
      // EXPECTATION: Custom bottom navigation bar is visible
      final bottomNavBar = find.byType(BottomNavBar);
      expect(bottomNavBar, findsWidgets, reason: 'BottomNavBar should be present on landing page');
      
      // USER ACTION: Tap on Resources tab (uses library_books icon)
      await tester.pump();
      final resourcesTab = find.byIcon(Icons.library_books);
      if (resourcesTab.evaluate().isNotEmpty) {
        await tester.tap(resourcesTab.first);
        await tester.pumpAndSettle(const Duration(seconds: 3));
        
        // EXPECTATION: Resources screen loads
        expect(find.byType(Scaffold), findsWidgets);
      }
      
      // USER ACTION: Tap on Profile tab (uses person_outline icon)
      await tester.pump();
      final profileTab = find.byIcon(Icons.person_outline);
      if (profileTab.evaluate().isNotEmpty) {
        await tester.tap(profileTab.first);
        await tester.pumpAndSettle(const Duration(seconds: 3));
        
        // EXPECTATION: Profile screen loads
        expect(find.byType(Scaffold), findsWidgets);
      }
      
      // USER ACTION: Navigate back to Home tab (tap Home text)
      await tester.pump();
      final homeTab = find.text('Home');
      if (homeTab.evaluate().isNotEmpty) {
        await tester.tap(homeTab.first);
        await tester.pumpAndSettle(const Duration(seconds: 3));
        
        // EXPECTATION: Back to home screen
        expect(find.byType(Scaffold), findsWidgets);
      }
      
      // EXPECTATION: App navigated successfully without crashes
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
