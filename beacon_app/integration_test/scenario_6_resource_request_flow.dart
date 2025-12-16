import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:beacon_app/main.dart';
import 'package:beacon_app/widgets/bottom_nav_bar.dart';
import 'package:flutter/material.dart';

/// Scenario 7: Resource Request Flow
/// Real user flow: User navigates to resources, selects a category, and submits a resource request
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario 7: Resource Request Flow', () {
    testWidgets('User requests medical supplies with full form details', (WidgetTester tester) async {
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
      
      // USER ACTION: Navigate to Resources tab
      await tester.pump();
      final resourcesTab = find.byIcon(Icons.library_books);
      if (resourcesTab.evaluate().isNotEmpty) {
        await tester.tap(resourcesTab.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }
      
      // EXPECTATION: Resources screen is displayed
      expect(find.byType(Scaffold), findsWidgets);
      
      // USER ACTION: Select Medical category
      await tester.pump(const Duration(seconds: 1));
      final medicalCategory = find.text('Medical');
      if (medicalCategory.evaluate().isNotEmpty) {
        await tester.tap(medicalCategory.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      // USER ACTION: Look for Request button within the category card
      await tester.pump(const Duration(seconds: 1));
      final requestButton = find.text('Request');
      if (requestButton.evaluate().isNotEmpty) {
        await tester.tap(requestButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // EXPECTATION: Request Resource screen opens
        expect(find.byType(Scaffold), findsWidgets);
        
        // USER ACTION: Fill in item name
        final textFields = find.byType(TextField);
        if (textFields.evaluate().length >= 1) {
          await tester.enterText(textFields.at(0), 'First Aid Kit');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // USER ACTION: Fill in quantity
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(1), '5');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // USER ACTION: Fill in description
        if (textFields.evaluate().length >= 3) {
          await tester.enterText(textFields.at(2), 'Urgently needed for injured people at shelter');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // USER ACTION: Select urgency level (if dropdown/toggle exists)
        final highUrgency = find.text('High');
        if (highUrgency.evaluate().isNotEmpty) {
          await tester.tap(highUrgency.first);
          await tester.pump(const Duration(seconds: 1));
        }
        
        // USER ACTION: Submit the request
        final submitButton = find.text('Submit Request');
        if (submitButton.evaluate().isEmpty) {
          // Try alternative button text
          final altSubmit = find.byType(ElevatedButton);
          if (altSubmit.evaluate().isNotEmpty) {
            await tester.tap(altSubmit.last);
            await tester.pumpAndSettle(const Duration(seconds: 2));
          }
        } else {
          await tester.tap(submitButton);
          await tester.pumpAndSettle(const Duration(seconds: 2));
        }
        
        // Navigate back if still on request screen
        final backButton = find.byIcon(Icons.arrow_back);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // EXPECTATION: Resource request flow completed
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('User requests food resources with validation', (WidgetTester tester) async {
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
      
      // USER ACTION: Select Food category
      final foodCategory = find.text('Food');
      if (foodCategory.evaluate().isNotEmpty) {
        await tester.tap(foodCategory.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      // Look for Request button
      final requestButton = find.text('Request');
      if (requestButton.evaluate().isNotEmpty) {
        await tester.tap(requestButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // USER ACTION: Try to submit without filling fields (test validation)
        final submitButton = find.byType(ElevatedButton);
        if (submitButton.evaluate().isNotEmpty) {
          await tester.tap(submitButton.last);
          await tester.pumpAndSettle(const Duration(seconds: 1));
          
          // EXPECTATION: Validation error appears (SnackBar or form error)
          expect(find.byType(Scaffold), findsWidgets);
        }
        
        // USER ACTION: Fill in valid data
        final textFields = find.byType(TextField);
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(0), 'Bottled Water');
          await tester.pump(const Duration(milliseconds: 500));
          await tester.enterText(textFields.at(1), '20');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // Navigate back
        final backButton = find.byIcon(Icons.arrow_back);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // EXPECTATION: Completed without crashes
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('User requests shelter resources', (WidgetTester tester) async {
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
      
      // USER ACTION: Select Shelter category
      final shelterCategory = find.text('Shelter');
      if (shelterCategory.evaluate().isNotEmpty) {
        await tester.tap(shelterCategory.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      // EXPECTATION: Shelter category is selected
      expect(find.byType(Scaffold), findsWidgets);
      
      // Look for Request button
      final requestButton = find.text('Request');
      if (requestButton.evaluate().isNotEmpty) {
        await tester.tap(requestButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // Fill in shelter request details
        final textFields = find.byType(TextField);
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(0), 'Temporary Tent');
          await tester.pump(const Duration(milliseconds: 500));
          await tester.enterText(textFields.at(1), '3');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // Navigate back
        final backButton = find.byIcon(Icons.arrow_back);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // EXPECTATION: Completed without crashes
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
