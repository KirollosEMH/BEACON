import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

/// Enum for different voice command types
enum VoiceCommandType {
  navigate,
  roomAction,
  resourceAction,
  messageAction,
  unknown,
}

/// Result of parsing a voice command
class VoiceCommandResult {
  final VoiceCommandType type;
  final String action;
  final String? target;
  final String? message;
  final bool isValid;

  VoiceCommandResult({
    required this.type,
    required this.action,
    this.target,
    this.message,
    this.isValid = true,
  });

  factory VoiceCommandResult.unknown() => VoiceCommandResult(
        type: VoiceCommandType.unknown,
        action: 'unknown',
        isValid: false,
      );
}

/// Service for handling speech-to-text and voice command parsing
class VoiceCommandService {
  static final VoiceCommandService _instance = VoiceCommandService._internal();
  factory VoiceCommandService() => _instance;
  VoiceCommandService._internal();

  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  bool _isListening = false;
  String _lastRecognizedWords = '';

  // Callbacks
  Function(String)? onResult;
  Function(bool)? onListeningStateChanged;
  Function(String)? onError;

  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;
  String get lastRecognizedWords => _lastRecognizedWords;

  /// Dispose the service
  void dispose() {
    stopListening();
  }

  /// Stop listening
  Future<void> stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
      onListeningStateChanged?.call(false);
      debugPrint('[VoiceCommand] Stopped listening');
    }
  }


}

