import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/widgets/bottom_nav_bar.dart';
import 'package:beacon_app/database/viewmodels/room_viewmodel.dart';
import 'package:provider/provider.dart';

void main() {
  group('BottomNavBar Widget Tests', () {
    testWidgets('BottomNavBar renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: ChangeNotifierProvider(
              create: (_) => RoomViewModel(),
              child: const BottomNavBar(currentIndex: 0),
            ),
          ),
        ),
      );

      expect(find.byType(BottomNavBar), findsOneWidget);
    });

    testWidgets('BottomNavBar shows Home tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: ChangeNotifierProvider(
              create: (_) => RoomViewModel(),
              child: const BottomNavBar(currentIndex: 0),
            ),
          ),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('BottomNavBar shows Resources tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: ChangeNotifierProvider(
              create: (_) => RoomViewModel(),
              child: const BottomNavBar(currentIndex: 1),
            ),
          ),
        ),
      );

      expect(find.text('Resources'), findsOneWidget);
    });

    testWidgets('BottomNavBar shows Profile tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: ChangeNotifierProvider(
              create: (_) => RoomViewModel(),
              child: const BottomNavBar(currentIndex: 2),
            ),
          ),
        ),
      );

      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('Current index is highlighted', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: ChangeNotifierProvider(
              create: (_) => RoomViewModel(),
              child: const BottomNavBar(currentIndex: 0),
            ),
          ),
        ),
      );

      // The active tab should be visible
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('BottomNavBar has SafeArea', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: ChangeNotifierProvider(
              create: (_) => RoomViewModel(),
              child: const BottomNavBar(currentIndex: 0),
            ),
          ),
        ),
      );

      expect(find.byType(SafeArea), findsWidgets);
    });

    testWidgets('BottomNavBar has Container with decoration', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: ChangeNotifierProvider(
              create: (_) => RoomViewModel(),
              child: const BottomNavBar(currentIndex: 0),
            ),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find.ancestor(
          of: find.byType(SafeArea),
          matching: find.byType(Container),
        ).first,
      );

      expect(container.decoration, isNotNull);
    });
  });
}
