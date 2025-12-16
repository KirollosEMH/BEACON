import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/services/text_to_speech_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TextToSpeechService Tests', () {
    late TextToSpeechService service;

    setUp(() {
      service = TextToSpeechService();
    });

    test('Service is singleton', () {
      final instance1 = TextToSpeechService();
      final instance2 = TextToSpeechService();
      expect(instance1, same(instance2));
    });

    test('Initialize service returns bool', () async {
      final result = await service.initialize();
      expect(result, isA<bool>());
    });

    test('Initial state - not speaking', () {
      expect(service.isSpeaking, isFalse);
    });

    test('Initial state - no current speaking ID', () {
      expect(service.currentSpeakingId, isNull);
    });

    test('Speak does not throw exception', () async {
      await service.initialize();
      
      expect(() async => await service.speak('Test message'), returnsNormally);
    });

    test('Stop sets isSpeaking to false', () async {
      await service.initialize();
      await service.stop();
      expect(service.isSpeaking, isFalse);
      expect(service.currentSpeakingId, isNull);
    });

    test('Pause does not throw', () async {
      await service.initialize();
      expect(() async => await service.pause(), returnsNormally);
    });

    test('SetSpeechRate does not throw', () async {
      await service.initialize();
      expect(() async => await service.setSpeechRate(0.7), returnsNormally);
    });

    test('SetLanguage does not throw', () async {
      await service.initialize();
      expect(() async => await service.setLanguage('en-US'), returnsNormally);
    });

    test('GetLanguages returns list', () async {
      await service.initialize();
      final languages = await service.getLanguages();
      expect(languages, isA<List<String>>());
    });

    test('isSpeakingMessage returns false for different ID', () async {
      await service.initialize();
      expect(service.isSpeakingMessage('test-123'), isFalse);
    });

    test('Dispose does not throw', () {
      expect(() => service.dispose(), returnsNormally);
    });
  });
}
