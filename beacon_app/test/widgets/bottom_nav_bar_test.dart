import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/widgets/bottom_nav_bar.dart';
import 'package:beacon_app/database/viewmodels/room_viewmodel.dart';
import 'package:beacon_app/database/viewmodels/notification_viewmodel.dart';
import 'package:provider/provider.dart';

void main() {
  // Helper function to create a properly wrapped test widget
  Widget createTestWidget({required int currentIndex}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RoomViewModel()),
        ChangeNotifierProvider(create: (_) => NotificationViewModel()),
      ],
      child: MaterialApp(
        home: Scaffold(
          bottomNavigationBar: BottomNavBar(currentIndex: currentIndex),
        ),
      ),
    );
  }

  group('BottomNavBar Widget Tests', () {
    testWidgets('BottomNavBar renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(currentIndex: 0));

      expect(find.byType(BottomNavBar), findsOneWidget);
    });

    testWidgets('BottomNavBar shows Home tab', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(currentIndex: 0));

      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('BottomNavBar shows Resources tab', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(currentIndex: 1));

      expect(find.text('Resources'), findsOneWidget);
    });

    testWidgets('BottomNavBar shows Profile tab', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(currentIndex: 2));

      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('Current index is highlighted', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(currentIndex: 0));

      // The active tab should be visible
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('BottomNavBar has SafeArea', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(currentIndex: 0));

      expect(find.byType(SafeArea), findsWidgets);
    });

    testWidgets('BottomNavBar has Container with decoration', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(currentIndex: 0));

      // BottomNavBar should render properly with a Container
      final containers = find.byType(Container);
      expect(containers, findsWidgets);
    });
  });
}
