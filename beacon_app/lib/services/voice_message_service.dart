import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:audioplayers/audioplayers.dart';

/// Service for handling voice message recording and playback
class VoiceMessageService {
  static final VoiceMessageService _instance = VoiceMessageService._internal();
  factory VoiceMessageService() => _instance;
  VoiceMessageService._internal();

  RecorderController? _recorderController;
  final AudioPlayer _player = AudioPlayer();

  bool _isRecording = false;
  bool _isPlaying = false;
  String? _currentlyPlayingPath;
  String? _currentRecordingPath;
  DateTime? _recordingStartTime;

  // Callbacks
  Function(bool)? onRecordingStateChanged;
  Function(bool)? onPlayingStateChanged;
  Function(Duration)? onPlaybackProgress;
  Function(Duration)? onRecordingDuration;

  bool get isRecording => _isRecording;
  bool get isPlaying => _isPlaying;
  String? get currentlyPlayingPath => _currentlyPlayingPath;

  Timer? _recordingTimer;

  /// Initialize the service
  Future<bool> initialize() async {
    try {
      _recorderController = RecorderController()
        ..androidEncoder = AndroidEncoder.aac
        ..androidOutputFormat = AndroidOutputFormat.mpeg4
        ..iosEncoder = IosEncoder.kAudioFormatMPEG4AAC
        ..sampleRate = 44100
        ..bitRate = 128000;

      // Set up player callbacks
      _player.onPlayerComplete.listen((_) {
        _isPlaying = false;
        _currentlyPlayingPath = null;
        onPlayingStateChanged?.call(false);
      });

      _player.onPositionChanged.listen((position) {
        onPlaybackProgress?.call(position);
      });

      debugPrint('[VoiceMessage] Service initialized');
      return true;
    } catch (e) {
      debugPrint('[VoiceMessage] Initialization error: $e');
      return false;
    }
  }

  /// Check if microphone permission is granted
  Future<bool> hasPermission() async {
    return _recorderController?.hasPermission ?? false;
  }

  /// Start recording a voice message
  Future<bool> startRecording() async {
    try {
      if (_isRecording) {
        await stopRecording();
      }

      if (_recorderController == null) {
        await initialize();
      }

      // Check permission
      final hasPermission = await _recorderController?.checkPermission() ?? false;
      if (!hasPermission) {
        debugPrint('[VoiceMessage] No microphone permission');
        return false;
      }

      // Get the path for the recording
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _currentRecordingPath = '${directory.path}/voice_message_$timestamp.m4a';

      // Start recording
      await _recorderController?.record(path: _currentRecordingPath);

      _isRecording = true;
      _recordingStartTime = DateTime.now();
      onRecordingStateChanged?.call(true);

      // Start recording timer
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_recordingStartTime != null) {
          final duration = DateTime.now().difference(_recordingStartTime!);
          onRecordingDuration?.call(duration);
        }
      });

      debugPrint('[VoiceMessage] Recording started: $_currentRecordingPath');
      return true;
    } catch (e) {
      debugPrint('[VoiceMessage] Error starting recording: $e');
      _isRecording = false;
      return false;
    }
  }

  /// Stop recording and return the path to the recording
  Future<RecordingResult?> stopRecording() async {
    try {
      if (!_isRecording) return null;

      _recordingTimer?.cancel();
      _recordingTimer = null;

      final path = await _recorderController?.stop();
      final duration = _recordingStartTime != null
          ? DateTime.now().difference(_recordingStartTime!).inSeconds
          : 0;

      _isRecording = false;
      _recordingStartTime = null;
      onRecordingStateChanged?.call(false);

      final recordingPath = path ?? _currentRecordingPath;
      if (recordingPath != null) {
        debugPrint('[VoiceMessage] Recording stopped: $recordingPath (${duration}s)');
        return RecordingResult(path: recordingPath, durationSeconds: duration);
      }
      return null;
    } catch (e) {
      debugPrint('[VoiceMessage] Error stopping recording: $e');
      _isRecording = false;
      return null;
    }
  }

  /// Cancel recording without saving
  Future<void> cancelRecording() async {
    try {
      _recordingTimer?.cancel();
      _recordingTimer = null;
      
      if (_isRecording) {
        final path = await _recorderController?.stop();
        if (path != null) {
          // Delete the recording
          final file = File(path);
          if (await file.exists()) {
            await file.delete();
          }
        }
      }
      
      _isRecording = false;
      _recordingStartTime = null;
      _currentRecordingPath = null;
      onRecordingStateChanged?.call(false);
      debugPrint('[VoiceMessage] Recording cancelled');
    } catch (e) {
      debugPrint('[VoiceMessage] Error cancelling recording: $e');
    }
  }

  /// Play a voice message from path
  Future<void> playFromPath(String path) async {
    try {
      if (_isPlaying) {
        await stop();
      }

      await _player.play(DeviceFileSource(path));
      _isPlaying = true;
      _currentlyPlayingPath = path;
      onPlayingStateChanged?.call(true);
      debugPrint('[VoiceMessage] Playing: $path');
    } catch (e) {
      debugPrint('[VoiceMessage] Error playing audio: $e');
    }
  }

  /// Play a voice message from bytes
  Future<void> playFromBytes(Uint8List bytes) async {
    try {
      if (_isPlaying) {
        await stop();
      }

      // Save bytes to temp file and play
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${directory.path}/temp_voice_$timestamp.m4a';
      final file = File(path);
      await file.writeAsBytes(bytes);

      await playFromPath(path);
    } catch (e) {
      debugPrint('[VoiceMessage] Error playing audio from bytes: $e');
    }
  }

  /// Stop playback
  Future<void> stop() async {
    try {
      await _player.stop();
      _isPlaying = false;
      _currentlyPlayingPath = null;
      onPlayingStateChanged?.call(false);
      debugPrint('[VoiceMessage] Playback stopped');
    } catch (e) {
      debugPrint('[VoiceMessage] Error stopping playback: $e');
    }
  }

  /// Pause playback
  Future<void> pause() async {
    try {
      await _player.pause();
      _isPlaying = false;
      onPlayingStateChanged?.call(false);
    } catch (e) {
      debugPrint('[VoiceMessage] Error pausing playback: $e');
    }
  }

  /// Resume playback
  Future<void> resume() async {
    try {
      await _player.resume();
      _isPlaying = true;
      onPlayingStateChanged?.call(true);
    } catch (e) {
      debugPrint('[VoiceMessage] Error resuming playback: $e');
    }
  }

  /// Get audio file as bytes (for transmission)
  Future<Uint8List?> getAudioBytes(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
      return null;
    } catch (e) {
      debugPrint('[VoiceMessage] Error reading audio file: $e');
      return null;
    }
  }

  /// Save audio bytes to file and return path
  Future<String?> saveAudioBytes(Uint8List bytes, String filename) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final voiceDir = Directory('${directory.path}/voice_messages');
      if (!await voiceDir.exists()) {
        await voiceDir.create(recursive: true);
      }
      
      final path = '${voiceDir.path}/$filename';
      final file = File(path);
      await file.writeAsBytes(bytes);
      
      debugPrint('[VoiceMessage] Audio saved: $path');
      return path;
    } catch (e) {
      debugPrint('[VoiceMessage] Error saving audio: $e');
      return null;
    }
  }

  /// Get duration of audio file
  Future<Duration?> getAudioDuration(String path) async {
    try {
      await _player.setSource(DeviceFileSource(path));
      return await _player.getDuration();
    } catch (e) {
      debugPrint('[VoiceMessage] Error getting duration: $e');
      return null;
    }
  }

  /// Dispose resources
  void dispose() {
    _recordingTimer?.cancel();
    _recorderController?.dispose();
    _player.dispose();
  }
}

/// Result of a recording
class RecordingResult {
  final String path;
  final int durationSeconds;

  RecordingResult({
    required this.path,
    required this.durationSeconds,
  });
}
