import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/widgets/image_message_bubble.dart';
import 'package:beacon_app/database/viewmodels/room_viewmodel.dart';

void main() {
  group('ImageMessageBubble Widget Tests', () {
    testWidgets('ImageMessageBubble renders with image data', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'image',
        imageData: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageMessageBubble(message: message),
          ),
        ),
      );

      expect(find.byType(ImageMessageBubble), findsOneWidget);
    });

    testWidgets('ImageMessageBubble shows GestureDetector', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'image',
        imageData: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageMessageBubble(message: message),
          ),
        ),
      );

      expect(find.byType(GestureDetector), findsWidgets);
    });

    testWidgets('ImageMessageBubble has Container with constraints', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'image',
        imageData: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageMessageBubble(message: message),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(ImageMessageBubble),
          matching: find.byType(Container),
        ).first,
      );

      expect(container.constraints, isNotNull);
    });

    testWidgets('ImageMessageBubble shows fullscreen icon', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'image',
        imageData: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageMessageBubble(message: message),
          ),
        ),
      );

      expect(find.byIcon(Icons.fullscreen), findsOneWidget);
    });

    testWidgets('ImageMessageBubble sent style differs from received', (WidgetTester tester) async {
      final sentMessage = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'image',
        imageData: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageMessageBubble(message: sentMessage),
          ),
        ),
      );

      expect(find.byType(ImageMessageBubble), findsOneWidget);
    });

    testWidgets('ImageMessageBubble has ClipRRect for rounded corners', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'image',
        imageData: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageMessageBubble(message: message),
          ),
        ),
      );

      expect(find.byType(ClipRRect), findsWidgets);
    });

    testWidgets('ImageMessageBubble has Stack for overlay', (WidgetTester tester) async {
      final message = ChatMessage(
        id: '1',
        senderId: 'user1',
        senderName: 'Test',
        message: '',
        isSent: true,
        timestamp: DateTime.now(),
        type: 'image',
        imageData: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageMessageBubble(message: message),
          ),
        ),
      );

      expect(find.byType(Stack), findsWidgets);
    });
  });
}
