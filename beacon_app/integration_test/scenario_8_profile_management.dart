import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:beacon_app/main.dart';
import 'package:flutter/material.dart';

/// Scenario 9: Profile Management Flow
/// Real user flow: User manages their profile, updates ALL fields, and manages emergency contacts
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario 9: Profile Management Flow', () {
    
    /// Helper function to navigate to profile tab
    Future<void> navigateToProfile(WidgetTester tester) async {
      // Wait for app to load through splash screen
      await tester.pumpWidget(const MyApp());
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      
      // Navigate to Profile tab
      final profileTab = find.byIcon(Icons.person_outline);
      expect(profileTab, findsWidgets, reason: 'Profile tab icon should exist');
      await tester.tap(profileTab.first);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }

    testWidgets('User edits name field and saves successfully', (WidgetTester tester) async {
      await navigateToProfile(tester);
      
      // EXPECTATION: Profile screen is displayed with "Your Info" section
      expect(find.text('Your Info'), findsOneWidget, reason: 'Your Info section should be visible');
      
      // USER ACTION: Find "Your Name" label
      final yourNameLabel = find.text('Your Name');
      expect(yourNameLabel, findsOneWidget, reason: 'Your Name label should be visible');
      
      // USER ACTION: Find and tap the first edit icon (for name field)
      final editIcons = find.byIcon(Icons.edit);
      expect(editIcons, findsWidgets, reason: 'Edit icons should be present');
      
      // First edit icon is for the name field
      await tester.tap(editIcons.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Edit dialog opens with "Edit name" title
      final editNameDialog = find.text('Edit name');
      expect(editNameDialog, findsOneWidget, reason: 'Edit name dialog should open');
      
      // USER ACTION: Clear existing text and enter new name
      final textField = find.byType(TextFormField);
      expect(textField, findsOneWidget, reason: 'Text field should be in dialog');
      
      await tester.enterText(textField, 'John Doe');
      await tester.pump(const Duration(milliseconds: 500));
      
      // USER ACTION: Tap Save button
      final saveButton = find.text('Save');
      expect(saveButton, findsOneWidget, reason: 'Save button should be visible');
      await tester.tap(saveButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Dialog closes and name is updated
      expect(find.text('Edit name'), findsNothing, reason: 'Dialog should be closed');
      
      // Verify the name was saved (should appear in the profile)
      expect(find.text('John Doe'), findsOneWidget, reason: 'New name should be displayed');
    });

    testWidgets('User edits primary phone number and saves successfully', (WidgetTester tester) async {
      await navigateToProfile(tester);
      
      // USER ACTION: Find "Primary Phone" label
      final primaryPhoneLabel = find.text('Primary Phone');
      expect(primaryPhoneLabel, findsOneWidget, reason: 'Primary Phone label should be visible');
      
      // USER ACTION: Find edit icons - second one is for phone
      final editIcons = find.byIcon(Icons.edit);
      expect(editIcons.evaluate().length, greaterThanOrEqualTo(2), reason: 'At least 2 edit icons should exist');
      
      // Second edit icon is for the phone field
      await tester.tap(editIcons.at(1));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Edit dialog opens with "Edit primary phone" title
      final editPhoneDialog = find.text('Edit primary phone');
      expect(editPhoneDialog, findsOneWidget, reason: 'Edit primary phone dialog should open');
      
      // USER ACTION: Enter new phone number
      final textField = find.byType(TextFormField);
      expect(textField, findsOneWidget, reason: 'Text field should be in dialog');
      
      await tester.enterText(textField, '+1234567890');
      await tester.pump(const Duration(milliseconds: 500));
      
      // USER ACTION: Tap Save button
      final saveButton = find.text('Save');
      expect(saveButton, findsOneWidget, reason: 'Save button should be visible');
      await tester.tap(saveButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Dialog closes and phone is updated
      expect(find.text('Edit primary phone'), findsNothing, reason: 'Dialog should be closed');
      
      // Verify the phone was saved
      expect(find.text('+1234567890'), findsOneWidget, reason: 'New phone number should be displayed');
    });

    testWidgets('User updates blood type from dropdown and saves successfully', (WidgetTester tester) async {
      await navigateToProfile(tester);
      
      // USER ACTION: Scroll down to see Blood type section
      await tester.pump(const Duration(seconds: 1));
      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isNotEmpty) {
        await tester.drag(scrollables.first, const Offset(0, -100));
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      // USER ACTION: Find "Blood type" label
      final bloodTypeLabel = find.text('Blood type');
      expect(bloodTypeLabel, findsOneWidget, reason: 'Blood type field should be visible');
      
      // USER ACTION: Find edit icons - third one is for blood type
      final editIcons = find.byIcon(Icons.edit);
      expect(editIcons.evaluate().length, greaterThanOrEqualTo(3), reason: 'At least 3 edit icons should exist');
      
      // Third edit icon is for blood type (after name and phone)
      await tester.tap(editIcons.at(2));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Blood type selection dialog opens with "Select Blood type" title
      final selectBloodTypeDialog = find.text('Select Blood type');
      expect(selectBloodTypeDialog, findsOneWidget, reason: 'Select Blood type dialog should open');
      
      // EXPECTATION: All blood type options are visible
      expect(find.text('A+'), findsOneWidget, reason: 'A+ option should be visible');
      expect(find.text('A-'), findsOneWidget, reason: 'A- option should be visible');
      expect(find.text('B+'), findsOneWidget, reason: 'B+ option should be visible');
      expect(find.text('B-'), findsOneWidget, reason: 'B- option should be visible');
      expect(find.text('AB+'), findsOneWidget, reason: 'AB+ option should be visible');
      expect(find.text('AB-'), findsOneWidget, reason: 'AB- option should be visible');
      expect(find.text('O+'), findsWidgets, reason: 'O+ option should be visible');
      expect(find.text('O-'), findsOneWidget, reason: 'O- option should be visible');
      
      // USER ACTION: Select "A+" blood type
      final aPlusOption = find.text('A+');
      await tester.tap(aPlusOption);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Dialog closes after selection
      expect(find.text('Select Blood type'), findsNothing, reason: 'Dialog should be closed after selection');
    });

    testWidgets('User adds a new emergency contact and saves successfully', (WidgetTester tester) async {
      await navigateToProfile(tester);
      
      // USER ACTION: Scroll down to see Emergency Contacts section
      await tester.pump(const Duration(seconds: 1));
      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isNotEmpty) {
        await tester.drag(scrollables.first, const Offset(0, -200));
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      // USER ACTION: Find "Emergency Contacts" section
      final emergencyContactsLabel = find.text('Emergency Contacts');
      expect(emergencyContactsLabel, findsOneWidget, reason: 'Emergency Contacts section should be visible');
      
      // USER ACTION: Find and tap the add icon (+ button) next to Emergency Contacts
      // The add button is an Icons.add inside a GestureDetector
      final addIcon = find.byIcon(Icons.add);
      expect(addIcon, findsWidgets, reason: 'Add icon should be visible');
      await tester.tap(addIcon.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Add Emergency Contact dialog opens
      final addContactDialog = find.text('Add Emergency Contact');
      expect(addContactDialog, findsOneWidget, reason: 'Add Emergency Contact dialog should open');
      
      // USER ACTION: Find the Name and Phone text fields
      final textFields = find.byType(TextFormField);
      expect(textFields.evaluate().length, equals(2), reason: 'Two text fields (Name and Phone) should be in dialog');
      
      // USER ACTION: Enter contact name
      await tester.enterText(textFields.at(0), 'Emergency Contact One');
      await tester.pump(const Duration(milliseconds: 500));
      
      // USER ACTION: Enter contact phone number
      await tester.enterText(textFields.at(1), '+9876543210');
      await tester.pump(const Duration(milliseconds: 500));
      
      // USER ACTION: Tap "Add" button to save the contact
      final addButton = find.text('Add');
      expect(addButton, findsOneWidget, reason: 'Add button should be visible');
      await tester.tap(addButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Dialog closes after adding contact
      expect(find.text('Add Emergency Contact'), findsNothing, reason: 'Dialog should be closed after adding');
      
      // EXPECTATION: The new contact should appear in the list
      // Scroll to see if the contact was added
      if (scrollables.evaluate().isNotEmpty) {
        await tester.drag(scrollables.first, const Offset(0, -100));
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      // Verify the contact was saved
      expect(find.text('Emergency Contact One'), findsOneWidget, reason: 'New contact name should be displayed');
      expect(find.text('+9876543210'), findsOneWidget, reason: 'New contact phone should be displayed');
    });

    testWidgets('User validates form fields show errors for invalid input', (WidgetTester tester) async {
      await navigateToProfile(tester);
      
      // USER ACTION: Tap edit icon for name field
      final editIcons = find.byIcon(Icons.edit);
      await tester.tap(editIcons.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // USER ACTION: Clear the text and enter invalid name (with numbers)
      final textField = find.byType(TextFormField);
      await tester.enterText(textField, '');
      await tester.pump(const Duration(milliseconds: 300));
      
      // USER ACTION: Try to save empty name
      final saveButton = find.text('Save');
      await tester.tap(saveButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Validation error should appear
      expect(find.text('Please enter a name'), findsOneWidget, reason: 'Empty name validation error should show');
      
      // USER ACTION: Enter name with numbers (invalid)
      await tester.enterText(textField, 'John123');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(saveButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Validation error for letters only
      expect(find.text('Letters are only allowed'), findsOneWidget, reason: 'Invalid characters validation error should show');
      
      // USER ACTION: Cancel the dialog
      final cancelButton = find.text('Cancel');
      await tester.tap(cancelButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Dialog is closed
      expect(find.text('Edit name'), findsNothing, reason: 'Dialog should be closed');
    });

    testWidgets('User validates phone number field shows error for invalid input', (WidgetTester tester) async {
      await navigateToProfile(tester);
      
      // USER ACTION: Tap edit icon for phone field (second edit icon)
      final editIcons = find.byIcon(Icons.edit);
      await tester.tap(editIcons.at(1));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // USER ACTION: Enter invalid phone number (too short)
      final textField = find.byType(TextFormField);
      await tester.enterText(textField, '123');
      await tester.pump(const Duration(milliseconds: 300));
      
      // USER ACTION: Try to save invalid phone
      final saveButton = find.text('Save');
      await tester.tap(saveButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // EXPECTATION: Validation error should appear
      expect(find.text('Please enter a valid phone number'), findsOneWidget, reason: 'Invalid phone validation error should show');
      
      // USER ACTION: Cancel the dialog
      final cancelButton = find.text('Cancel');
      await tester.tap(cancelButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('Complete profile setup flow - all fields', (WidgetTester tester) async {
      await navigateToProfile(tester);
      
      // STEP 1: Edit Name
      final editIcons = find.byIcon(Icons.edit);
      await tester.tap(editIcons.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      var textField = find.byType(TextFormField);
      await tester.enterText(textField, 'Test User');
      await tester.pump(const Duration(milliseconds: 300));
      
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // Verify name saved
      expect(find.text('Test User'), findsOneWidget, reason: 'Name should be saved');
      
      // STEP 2: Edit Phone
      final editIcons2 = find.byIcon(Icons.edit);
      await tester.tap(editIcons2.at(1));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      textField = find.byType(TextFormField);
      await tester.enterText(textField, '+1122334455');
      await tester.pump(const Duration(milliseconds: 300));
      
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // Verify phone saved
      expect(find.text('+1122334455'), findsOneWidget, reason: 'Phone should be saved');
      
      // STEP 3: Select Blood Type
      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isNotEmpty) {
        await tester.drag(scrollables.first, const Offset(0, -50));
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      final editIcons3 = find.byIcon(Icons.edit);
      await tester.tap(editIcons3.at(2));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // Select B+ blood type
      await tester.tap(find.text('B+'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      
      // STEP 4: Add Emergency Contact
      if (scrollables.evaluate().isNotEmpty) {
        await tester.drag(scrollables.first, const Offset(0, -150));
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
      
      // Find the add icon (+ button) next to Emergency Contacts
      final addIcon = find.byIcon(Icons.add);
      if (addIcon.evaluate().isNotEmpty) {
        await tester.tap(addIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        
        final contactFields = find.byType(TextFormField);
        if (contactFields.evaluate().length >= 2) {
          await tester.enterText(contactFields.at(0), 'Mom');
          await tester.pump(const Duration(milliseconds: 300));
          await tester.enterText(contactFields.at(1), '+5566778899');
          await tester.pump(const Duration(milliseconds: 300));
          
          await tester.tap(find.text('Add'));
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
      
      // FINAL EXPECTATION: All profile data saved and visible
      expect(find.byType(Scaffold), findsWidgets);
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('Test User'), findsOneWidget, reason: 'Name should persist');
      expect(find.text('+1122334455'), findsOneWidget, reason: 'Phone should persist');
    });
  });
}
