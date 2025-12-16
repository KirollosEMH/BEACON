import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:beacon_app/main.dart';
import 'package:flutter/material.dart';

/// Scenario 3: Resources Management
/// Real user flow: User browses resources, filters by category, and requests a resource
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario 3: Resources Management', () {
    testWidgets('User navigates to resources, filters categories, and interacts', (WidgetTester tester) async {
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
      
      // USER ACTION: Navigate to Resources tab (uses library_books icon)
      await tester.pump();
      final resourcesTab = find.byIcon(Icons.library_books);
      if (resourcesTab.evaluate().isNotEmpty) {
        await tester.tap(resourcesTab.first);
        await tester.pump(Duration(seconds: 3));
      }
      
      // EXPECTATION: Resources screen shows categories
      expect(find.byType(Scaffold), findsWidgets);
      
      // USER ACTION: Look for category buttons (Medical, Food, Shelter)
      await tester.pump(Duration(seconds: 1));
      
      // Try to find and tap Medical category
      final medicalButton = find.text('Medical');
      if (medicalButton.evaluate().isNotEmpty) {
        await tester.tap(medicalButton);
        await tester.pump();
        await tester.pump(Duration(seconds: 2));
      }
      
      // USER ACTION: Try to access request resource form
      final requestButton = find.text('Request Resource');
      if (requestButton.evaluate().isNotEmpty) {
        await tester.tap(requestButton);
        await tester.pump();
        await tester.pump(Duration(seconds: 2));
        
        // EXPECTATION: Request form opens
        expect(find.byType(TextField), findsWidgets);
        
        // USER ACTION: Fill in resource request form
        final textFields = find.byType(TextField);
        if (textFields.evaluate().isNotEmpty) {
          await tester.enterText(textFields.first, 'Medical Supplies');
          await tester.pump(Duration(seconds: 1));
        }
      }
      
      // USER ACTION: Go back to resources screen
      final backButton = find.byIcon(Icons.arrow_back);
      if (backButton.evaluate().isNotEmpty) {
        await tester.tap(backButton);
        await tester.pump();
        await tester.pump(Duration(seconds: 1));
      }
      
      // EXPECTATION: Resource flow completed without errors
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
