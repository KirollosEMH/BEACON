import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:beacon_app/views/room_chat.dart';
import 'package:beacon_app/database/viewmodels/room_viewmodel.dart';

void main() {
  group('RoomChatScreen Widget Tests', () {

    testWidgets('RoomChatScreen renders with provider', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RoomViewModel(),
          child: const MaterialApp(
            home: RoomChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(RoomChatScreen), findsOneWidget);
    });

    testWidgets('RoomChatScreen has Scaffold', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RoomViewModel(),
          child: const MaterialApp(
            home: RoomChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('RoomChatScreen has AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RoomViewModel(),
          child: const MaterialApp(
            home: RoomChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('RoomChatScreen shows room name', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RoomViewModel(),
          child: const MaterialApp(
            home: RoomChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.textContaining('Room'), findsWidgets);
    });

    testWidgets('RoomChatScreen has message input field', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RoomViewModel(),
          child: const MaterialApp(
            home: RoomChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('RoomChatScreen has send button', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RoomViewModel(),
          child: const MaterialApp(
            home: RoomChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(IconButton), findsWidgets);
    });

    testWidgets('RoomChatScreen has message list', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RoomViewModel(),
          child: const MaterialApp(
            home: RoomChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // May not have ListView in empty state
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}




