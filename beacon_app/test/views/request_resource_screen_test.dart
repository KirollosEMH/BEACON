import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:beacon_app/views/request_resource_screen.dart';
import 'package:beacon_app/database/viewmodels/room_viewmodel.dart';

void main() {
  group('RequestResourceScreen Widget Tests', () {
    testWidgets('RequestResourceScreen renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RoomViewModel(),
          child: const MaterialApp(
            home: RequestResourceScreen(category: "Medical"),
          ),
        ),
      );

      expect(find.byType(RequestResourceScreen), findsOneWidget);
    });

    testWidgets('RequestResourceScreen has Scaffold', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: RequestResourceScreen(category: "Medical"))));

      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('RequestResourceScreen has AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: RequestResourceScreen(category: "Medical"))));

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('RequestResourceScreen shows title', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: RequestResourceScreen(category: "Medical"))));

      expect(find.textContaining('Request'), findsWidgets);
    });

    testWidgets('RequestResourceScreen has form fields', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: RequestResourceScreen(category: "Medical"))));

      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('RequestResourceScreen has submit button', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: RequestResourceScreen(category: "Medical"))));

      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('RequestResourceScreen has ScrollView', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: RequestResourceScreen(category: "Medical"))));

      expect(find.byType(SingleChildScrollView), findsWidgets);
    });
  });
}






