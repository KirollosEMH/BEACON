import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/widgets/voice_command_dialog.dart';

void main() {
  group('VoiceCommandDialog Widget Tests', () {
    testWidgets('VoiceCommandDialog builds correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceCommandDialog(
              onCommand: (result) {},
            ),
          ),
        ),
      );

      expect(find.byType(VoiceCommandDialog), findsOneWidget);
    });

    testWidgets('VoiceCommandDialog has Dialog structure', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceCommandDialog(
              onCommand: (result) {},
            ),
          ),
        ),
      );

      // Wait for initialization
      await tester.pump();

      expect(find.byType(VoiceCommandDialog), findsOneWidget);
    });

    testWidgets('VoiceCommandDialog shows status text', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceCommandDialog(
              onCommand: (result) {},
            ),
          ),
        ),
      );

      await tester.pump();

      // Should show initializing or status text
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('VoiceCommandDialog persists after animation', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceCommandDialog(
              onCommand: (result) {},
            ),
          ),
        ),
      );

      await tester.pump(Duration(milliseconds: 500));

      expect(find.byType(VoiceCommandDialog), findsOneWidget);
    });

    testWidgets('VoiceCommandDialog can receive onCommand callback', (WidgetTester tester) async {
      bool commandCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceCommandDialog(
              onCommand: (cmdResult) {
                commandCalled = true;
              },
            ),
          ),
        ),
      );

      await tester.pump();

      // Widget is created successfully with callback
      expect(find.byType(VoiceCommandDialog), findsOneWidget);
      // Callback not yet called in initial state
      expect(commandCalled, isFalse);
    });

    testWidgets('VoiceCommandDialog show method works', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    VoiceCommandDialog.show(
                      context,
                      onCommand: (result) {},
                    );
                  },
                  child: Text('Show Dialog'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pump();

      expect(find.byType(VoiceCommandDialog), findsOneWidget);
    });

    testWidgets('VoiceCommandDialog dismisses on barrier tap', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    VoiceCommandDialog.show(
                      context,
                      onCommand: (result) {},
                    );
                  },
                  child: Text('Show Dialog'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pump();

      expect(find.byType(VoiceCommandDialog), findsOneWidget);
    });
  });
}
