import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:beacon_app/views/create_room.dart';
import 'package:beacon_app/database/viewmodels/room_viewmodel.dart';
import 'package:beacon_app/database/viewmodels/user_viewmodel.dart';

void main() {
  group('CreateRoomScreen Widget Tests', () {
    testWidgets('CreateRoomScreen renders with provider', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => RoomViewModel()),
            ChangeNotifierProvider(create: (_) => UserViewModel()),
          ],
          child: const MaterialApp(
            home: CreateRoomScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(CreateRoomScreen), findsOneWidget);
    });

    testWidgets('CreateRoomScreen has Scaffold', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(providers: [ChangeNotifierProvider(create: (_) => RoomViewModel()), ChangeNotifierProvider(create: (_) => UserViewModel())], child: const MaterialApp(
            home: CreateRoomScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('CreateRoomScreen has AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(providers: [ChangeNotifierProvider(create: (_) => RoomViewModel()), ChangeNotifierProvider(create: (_) => UserViewModel())], child: const MaterialApp(
            home: CreateRoomScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('CreateRoomScreen shows title', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(providers: [ChangeNotifierProvider(create: (_) => RoomViewModel()), ChangeNotifierProvider(create: (_) => UserViewModel())], child: const MaterialApp(
            home: CreateRoomScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Create Room'), findsWidgets);
    });

    testWidgets('CreateRoomScreen has form fields', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(providers: [ChangeNotifierProvider(create: (_) => RoomViewModel()), ChangeNotifierProvider(create: (_) => UserViewModel())], child: const MaterialApp(
            home: CreateRoomScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('CreateRoomScreen has create button', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(providers: [ChangeNotifierProvider(create: (_) => RoomViewModel()), ChangeNotifierProvider(create: (_) => UserViewModel())], child: const MaterialApp(
            home: CreateRoomScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('CreateRoomScreen has ScrollView', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(providers: [ChangeNotifierProvider(create: (_) => RoomViewModel()), ChangeNotifierProvider(create: (_) => UserViewModel())], child: const MaterialApp(
            home: CreateRoomScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}





