import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:beacon_app/main.dart';
import 'package:beacon_app/widgets/bottom_nav_bar.dart';
import 'package:flutter/material.dart';

/// Scenario 1: App Launch and Initialization
/// This scenario tests the complete app startup process
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario 1: App Launch and Initialization', () {
    testWidgets('Complete app launch flow', (WidgetTester tester) async {
      // Start the app using pumpWidget
      await tester.pumpWidget(const MyApp());
      
      // Wait for initial frame to render
      await tester.pump();

      // Verify MaterialApp is created
      expect(find.byType(MaterialApp), findsOneWidget);
      
      // Verify theme is applied
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.theme, isNotNull);
      
      // Verify Scaffold is rendered (splash screen has scaffold)
      expect(find.byType(Scaffold), findsWidgets);
      
      // Wait for splash screen animation (900ms) and navigation timer (2000ms)
      // Using multiple pumps to advance the timer properly
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      
      // Allow navigation and landing page to build
      await tester.pumpAndSettle(const Duration(seconds: 3));
      
      // Verify we're on the landing page (has custom bottom nav) - use findsWidgets to be flexible
      final bottomNavFinder = find.byType(BottomNavBar);
      expect(bottomNavFinder, findsWidgets, reason: 'BottomNavBar should be present on landing page');
      
      // Verify app is stable and responsive
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
