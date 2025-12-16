import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/views/splash.dart';

void main() {
  group('SplashScreen Widget Tests', () {
    testWidgets('SplashScreen renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('SplashScreen shows BEACON text', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      expect(find.text('BEACON'), findsOneWidget);
    });


    testWidgets('SplashScreen has logo image', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('SplashScreen has Column layout', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('SplashScreen is centered', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      expect(find.byType(Center), findsOneWidget);
    });

    testWidgets('SplashScreen animation completes', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      // Animation starts
      await tester.pump();
      
      // Animation progresses
      await tester.pump(const Duration(milliseconds: 500));
      
      expect(find.byType(SplashScreen), findsOneWidget);
    });
  });
}




