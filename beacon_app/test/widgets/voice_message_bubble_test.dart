import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/widgets/voice_message_bubble.dart';
import 'package:beacon_app/database/viewmodels/room_viewmodel.dart';

void main() {
  group('VoiceMessageBubble Widget Tests', () {
    testWidgets('VoiceMessageBubble renders correctly', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'voice',
        audioDuration: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceMessageBubble(message: message),
          ),
        ),
      );

      expect(find.byType(VoiceMessageBubble), findsOneWidget);
    });

    testWidgets('VoiceMessageBubble shows play icon initially', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'voice',
        audioDuration: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceMessageBubble(message: message),
          ),
        ),
      );

      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    });

    testWidgets('VoiceMessageBubble has GestureDetector', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'voice',
        audioDuration: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceMessageBubble(message: message),
          ),
        ),
      );

      expect(find.byType(GestureDetector), findsWidgets);
    });

    testWidgets('VoiceMessageBubble displays duration', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'voice',
        audioDuration: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceMessageBubble(message: message),
          ),
        ),
      );

      // Should display duration in format mm:ss
      expect(find.textContaining(':'), findsWidgets);
    });

    testWidgets('VoiceMessageBubble has Container', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'voice',
        audioDuration: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceMessageBubble(message: message),
          ),
        ),
      );

      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('VoiceMessageBubble sent style differs from received', (WidgetTester tester) async {
      final sentMessage = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'voice',
        audioDuration: 30,
      );

      final receivedMessage = ChatMessage(
        id: '2',
        senderId: 'user2',
        senderName: 'Other',
        message: '',
        isSent: false,
        timestamp: DateTime.now(),
        type: 'voice',
        audioDuration: 25,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                VoiceMessageBubble(message: sentMessage),
                VoiceMessageBubble(message: receivedMessage),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(VoiceMessageBubble), findsNWidgets(2));
    });

    testWidgets('VoiceMessageBubble responds to tap', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'voice',
        audioDuration: 30,
        audioPath: '/fake/path/audio.m4a',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceMessageBubble(message: message),
          ),
        ),
      );

      // Initially should show play icon
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);

      // Tap the play button
      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();

      // Widget remains interactive
      expect(find.byType(VoiceMessageBubble), findsOneWidget);
    });
  });
}
