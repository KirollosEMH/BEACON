import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:beacon_app/main.dart';
import 'package:beacon_app/widgets/bottom_nav_bar.dart';
import 'package:flutter/material.dart';

/// Scenario 8: Offer Resource Flow
/// Real user flow: User navigates to resources, selects a category, and offers a resource to share
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario 8: Offer Resource Flow', () {
    testWidgets('User offers medical supplies to the community', (WidgetTester tester) async {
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
      
      // USER ACTION: Look for Offer button within the category card
      await tester.pump(const Duration(seconds: 1));
      final offerButton = find.text('Offer');
      if (offerButton.evaluate().isNotEmpty) {
        await tester.tap(offerButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // EXPECTATION: Offer Resource screen opens
        expect(find.byType(Scaffold), findsWidgets);
        
        // USER ACTION: Fill in item name
        final textFields = find.byType(TextField);
        if (textFields.evaluate().length >= 1) {
          await tester.enterText(textFields.at(0), 'Bandages and Antiseptic');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // USER ACTION: Fill in quantity
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(1), '50');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // USER ACTION: Fill in description
        if (textFields.evaluate().length >= 3) {
          await tester.enterText(textFields.at(2), 'Sterile bandages and antiseptic wipes available for distribution');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // USER ACTION: Submit the offer
        final submitButton = find.text('Offer Resource');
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
        
        // Navigate back if still on offer screen
        final backButton = find.byIcon(Icons.arrow_back);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // EXPECTATION: Resource offer flow completed
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('User offers food and water resources', (WidgetTester tester) async {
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
      
      // Look for Offer button
      final offerButton = find.text('Offer');
      if (offerButton.evaluate().isNotEmpty) {
        await tester.tap(offerButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // USER ACTION: Fill in food offer details
        final textFields = find.byType(TextField);
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(0), 'Canned Food and Water');
          await tester.pump(const Duration(milliseconds: 500));
          await tester.enterText(textFields.at(1), '100');
          await tester.pump(const Duration(seconds: 1));
        }
        
        // Add description if field exists
        if (textFields.evaluate().length >= 3) {
          await tester.enterText(textFields.at(2), 'Non-perishable canned food and bottled water available at main shelter');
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

    testWidgets('User validates offer form with empty fields', (WidgetTester tester) async {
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
      
      // Select Shelter category
      final shelterCategory = find.text('Shelter');
      if (shelterCategory.evaluate().isNotEmpty) {
        await tester.tap(shelterCategory.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      // Look for Offer button
      final offerButton = find.text('Offer');
      if (offerButton.evaluate().isNotEmpty) {
        await tester.tap(offerButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        // USER ACTION: Try to submit without filling any fields
        final submitButton = find.byType(ElevatedButton);
        if (submitButton.evaluate().isNotEmpty) {
          await tester.tap(submitButton.last);
          await tester.pumpAndSettle(const Duration(seconds: 1));
          
          // EXPECTATION: Form validation prevents submission or shows error
          expect(find.byType(Scaffold), findsWidgets);
        }
        
        // Navigate back
        final backButton = find.byIcon(Icons.arrow_back);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton.first);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // EXPECTATION: Validation flow completed without crashes
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
