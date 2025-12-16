import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:beacon_app/views/offer_resource_screen.dart';
import 'package:beacon_app/database/viewmodels/room_viewmodel.dart';

void main() {
  group('OfferResourceScreen Widget Tests', () {
    testWidgets('OfferResourceScreen renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RoomViewModel(),
          child: const MaterialApp(
            home: OfferResourceScreen(category: "Medical"),
          ),
        ),
      );

      expect(find.byType(OfferResourceScreen), findsOneWidget);
    });

    testWidgets('OfferResourceScreen has Scaffold', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: OfferResourceScreen(category: "Medical"))));

      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('OfferResourceScreen has AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: OfferResourceScreen(category: "Medical"))));

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('OfferResourceScreen shows title', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: OfferResourceScreen(category: "Medical"))));

      expect(find.textContaining('Offer'), findsWidgets);
    });

    testWidgets('OfferResourceScreen has form fields', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: OfferResourceScreen(category: "Medical"))));

      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('OfferResourceScreen has submit button', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: OfferResourceScreen(category: "Medical"))));

      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('OfferResourceScreen has ScrollView', (WidgetTester tester) async {
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => RoomViewModel(), child: const MaterialApp(home: OfferResourceScreen(category: "Medical"))));

      expect(find.byType(SingleChildScrollView), findsWidgets);
    });
  });
}






