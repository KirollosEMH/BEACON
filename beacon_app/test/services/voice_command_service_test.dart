import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/services/voice_command_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VoiceCommandService Tests', () {
    late VoiceCommandService service;

    setUp(() {
      service = VoiceCommandService();
    });

    test('Service is singleton', () {
      final instance1 = VoiceCommandService();
      final instance2 = VoiceCommandService();
      expect(instance1, same(instance2));
    });

    test('Initial state - not listening', () {
      expect(service.isListening, isFalse);
    });

    test('Initial state - no recognized words', () {
      expect(service.lastRecognizedWords, isEmpty);
    });

    test('Parse navigation command to home', () {
      final result = service.parseCommand('Go to home');
      expect(result.type, equals(VoiceCommandType.navigate));
      expect(result.isValid, isTrue);
      expect(result.action, equals('navigate'));
    });

    test('Parse navigation command to resources', () {
      final result = service.parseCommand('Open resources');
      expect(result.type, equals(VoiceCommandType.navigate));
      expect(result.target, equals('resources'));
    });

    test('Parse navigation command to profile', () {
      final result = service.parseCommand('Show me profile');
      expect(result.type, equals(VoiceCommandType.navigate));
      expect(result.target, equals('profile'));
    });

    test('Parse room command - create', () {
      final result = service.parseCommand('Create room');
      expect(result.type, equals(VoiceCommandType.roomAction));
      expect(result.action, equals('create_room'));
    });

    test('Parse room command - join', () {
      final result = service.parseCommand('Join room');
      expect(result.type, equals(VoiceCommandType.roomAction));
      expect(result.action, equals('join_room'));
    });

    test('Parse room command - leave', () {
      final result = service.parseCommand('Leave room');
      expect(result.type, equals(VoiceCommandType.roomAction));
      expect(result.action, equals('leave_room'));
    });

    test('Parse resource command - offer', () {
      final result = service.parseCommand('Offer resource water');
      expect(result.type, equals(VoiceCommandType.resourceAction));
      expect(result.action, equals('offer_resource'));
    });

    test('Parse resource command - request', () {
      final result = service.parseCommand('Request resource food');
      expect(result.type, equals(VoiceCommandType.resourceAction));
      expect(result.action, equals('request_resource'));
    });

    test('Parse message command', () {
      final result = service.parseCommand('Send message hello everyone');
      expect(result.type, equals(VoiceCommandType.messageAction));
      expect(result.action, isNotEmpty);
    });

    test('Parse emergency command', () {
      final result = service.parseCommand('Emergency help needed');
      expect(result.type, equals(VoiceCommandType.resourceAction));
      expect(result.action, equals('emergency'));
    });

    test('Parse SOS command', () {
      final result = service.parseCommand('SOS');
      expect(result.type, equals(VoiceCommandType.roomAction));
      expect(result.action, equals('emergency'));
    });

    test('Parse unknown command returns invalid', () {
      final result = service.parseCommand('Random gibberish text');
      expect(result.type, equals(VoiceCommandType.unknown));
      expect(result.isValid, isFalse);
      expect(result.action, equals('unknown'));
    });

    test('Initialize service returns bool', () async {
      final result = await service.initialize();
      expect(result, isA<bool>());
    });

    test('Stop listening sets isListening to false', () async {
      await service.stopListening();
      expect(service.isListening, isFalse);
    });

    test('Dispose does not throw', () {
      expect(() => service.dispose(), returnsNormally);
    });
  });

  group('VoiceCommandResult Tests', () {
    test('Create valid command result', () {
      final result = VoiceCommandResult(
        type: VoiceCommandType.navigate,
        action: 'home',
        isValid: true,
      );

      expect(result.type, equals(VoiceCommandType.navigate));
      expect(result.action, equals('home'));
      expect(result.isValid, isTrue);
    });

    test('Create unknown command result', () {
      final result = VoiceCommandResult.unknown();

      expect(result.type, equals(VoiceCommandType.unknown));
      expect(result.action, equals('unknown'));
      expect(result.isValid, isFalse);
    });

    test('Command result with target', () {
      final result = VoiceCommandResult(
        type: VoiceCommandType.resourceAction,
        action: 'offer',
        target: 'water',
      );

      expect(result.target, equals('water'));
    });

    test('Command result with message', () {
      final result = VoiceCommandResult(
        type: VoiceCommandType.messageAction,
        action: 'send',
        message: 'Hello world',
      );

      expect(result.message, equals('Hello world'));
    });
  });
}
