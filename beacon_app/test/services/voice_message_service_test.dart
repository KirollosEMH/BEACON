import 'package:flutter_test/flutter_test.dart';
import 'package:beacon_app/services/voice_message_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VoiceMessageService Tests', () {
    late VoiceMessageService service;

    setUp(() {
      service = VoiceMessageService();
    });

    test('Service is singleton', () {
      final instance1 = VoiceMessageService();
      final instance2 = VoiceMessageService();
      expect(instance1, equals(instance2));
    });

    test('Initial state - not recording', () {
      expect(service.isRecording, isFalse);
    });

    test('Initial state - not playing', () {
      expect(service.isPlaying, isFalse);
    });

    test('Initial state - no current playing path', () {
      expect(service.currentlyPlayingPath, isNull);
    });

    test('Initialize service returns bool', () async {
      final result = await service.initialize();
      expect(result, isA<bool>());
    });

    test('Has permission returns bool', () async {
      final hasPermission = await service.hasPermission();
      expect(hasPermission, isA<bool>());
    });

    test('Stop recording when not recording returns null', () async {
      final result = await service.stopRecording();
      expect(result, isNull);
    });

    test('Cancel recording sets isRecording to false', () async {
      await service.cancelRecording();
      expect(service.isRecording, isFalse);
    });

    test('Stop sets isPlaying to false', () async {
      await service.stop();
      expect(service.isPlaying, isFalse);
      expect(service.currentlyPlayingPath, isNull);
    });

    test('Pause does not throw', () async {
      expect(() async => await service.pause(), returnsNormally);
    });

    test('Resume does not throw', () async {
      expect(() async => await service.resume(), returnsNormally);
    });

    test('Dispose does not throw', () {
      expect(() => service.dispose(), returnsNormally);
    });
  });

  group('RecordingResult Tests', () {
    test('Create recording result', () {
      final result = RecordingResult(
        path: '/path/to/recording.m4a',
        durationSeconds: 30,
      );

      expect(result.path, equals('/path/to/recording.m4a'));
      expect(result.durationSeconds, equals(30));
    });

    test('Recording result accepts zero duration', () {
      final result = RecordingResult(
        path: '/path/to/recording.m4a',
        durationSeconds: 0,
      );

      expect(result.path, isNotEmpty);
      expect(result.durationSeconds, equals(0));
      expect(result.durationSeconds, isNonNegative);
    });
  });
}
