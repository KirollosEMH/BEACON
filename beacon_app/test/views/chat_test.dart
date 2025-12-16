import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/views/chat.dart';

void main() {
  group('ChatCustom Widget Tests', () {
    testWidgets('ChatCustom renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatCustom(userName: "Test User"),
        ),
      );

      expect(find.byType(ChatCustom), findsOneWidget);
    });

    testWidgets('ChatCustom has Scaffold', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatCustom(userName: "Test User"),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('ChatCustom has AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatCustom(userName: "Test User"),
        ),
      );

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('ChatCustom shows title', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatCustom(userName: "Test User"),
        ),
      );

      expect(find.textContaining('Chat'), findsWidgets);
    });

    testWidgets('ChatCustom has message input', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatCustom(userName: "Test User"),
        ),
      );

      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('ChatCustom has send button', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatCustom(userName: "Test User"),
        ),
      );

      expect(find.byType(IconButton), findsWidgets);
    });

    testWidgets('ChatCustom has message list', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatCustom(userName: "Test User"),
        ),
      );

      expect(find.byType(ListView), findsWidgets);
    });

  });
}







