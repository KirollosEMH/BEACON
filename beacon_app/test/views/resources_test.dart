import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/views/resources.dart';

void main() {
  group('ResourcesScreen Widget Tests', () {
    testWidgets('ResourcesScreen renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ResourcesScreen(),
        ),
      );

      expect(find.byType(ResourcesScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('ResourcesScreen has AppBar with title', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ResourcesScreen(),
        ),
      );

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Resource Sharing'), findsOneWidget);
    });

    testWidgets('ResourcesScreen shows category buttons', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ResourcesScreen(),
        ),
      );

      expect(find.text('Medical'), findsOneWidget);
      expect(find.text('Shelter'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);
    });

    testWidgets('ResourcesScreen has medical icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ResourcesScreen(),
        ),
      );

      // Icon may appear multiple times
      expect(find.byIcon(Icons.monitor_heart), findsWidgets);
    });

    testWidgets('ResourcesScreen has shelter icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ResourcesScreen(),
        ),
      );

      expect(find.byIcon(Icons.house_rounded), findsOneWidget);
    });

    testWidgets('ResourcesScreen has food icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ResourcesScreen(),
        ),
      );

      expect(find.byIcon(Icons.restaurant), findsOneWidget);
    });

    testWidgets('ResourcesScreen category selection works', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ResourcesScreen(),
        ),
      );

      // Tap on Shelter category
      await tester.tap(find.text('Shelter'));
      await tester.pumpAndSettle();

      expect(find.text('Shelter'), findsOneWidget);
    });

    testWidgets('ResourcesScreen has ScrollView', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ResourcesScreen(),
        ),
      );

      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

  });
}




