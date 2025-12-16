import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Service for Text-to-Speech functionality
class TextToSpeechService {
  static final TextToSpeechService _instance = TextToSpeechService._internal();
  factory TextToSpeechService() => _instance;
  TextToSpeechService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  bool _isSpeaking = false;
  String? _currentSpeakingId;

  // Callbacks
  Function(bool)? onSpeakingStateChanged;
  Function(String)? onCurrentWordChanged;

  bool get isSpeaking => _isSpeaking;
  String? get currentSpeakingId => _currentSpeakingId;

  /// Initialize the TTS engine
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Set up callbacks
      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
        onSpeakingStateChanged?.call(true);
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
        _currentSpeakingId = null;
        onSpeakingStateChanged?.call(false);
      });

      _flutterTts.setCancelHandler(() {
        _isSpeaking = false;
        _currentSpeakingId = null;
        onSpeakingStateChanged?.call(false);
      });

      _flutterTts.setErrorHandler((msg) {
        debugPrint('[TTS] Error: $msg');
        _isSpeaking = false;
        _currentSpeakingId = null;
        onSpeakingStateChanged?.call(false);
      });

      // Configure TTS settings
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setSpeechRate(0.5); // Normal speed
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      // Check if specific language is available
      final languages = await _flutterTts.getLanguages;
      debugPrint('[TTS] Available languages: $languages');

      _isInitialized = true;
      debugPrint('[TTS] Initialized successfully');
      return true;
    } catch (e) {
      debugPrint('[TTS] Initialization error: $e');
      return false;
    }
  }

  /// Speak the given text
  Future<void> speak(String text, {String? messageId}) async {
    if (!_isInitialized) {
      final success = await initialize();
      if (!success) {
        debugPrint('[TTS] Failed to initialize, cannot speak');
        return;
      }
    }

    try {
      // Stop any current speech first
      if (_isSpeaking) {
        await _flutterTts.stop();
        // Brief delay to ensure stop completes
        await Future.delayed(const Duration(milliseconds: 100));
      }

      // Set state before speaking
      _currentSpeakingId = messageId;
      _isSpeaking = true;
      onSpeakingStateChanged?.call(true);
      
      // Start speaking
      final result = await _flutterTts.speak(text);
      debugPrint('[TTS] Speaking result: $result, text: ${text.substring(0, text.length > 50 ? 50 : text.length)}...');
      
      // If speak returns immediately with no result, the handlers will fire
      // But if it failed, reset state
      if (result != 1) {
        _isSpeaking = false;
        _currentSpeakingId = null;
        onSpeakingStateChanged?.call(false);
      }
    } catch (e) {
      debugPrint('[TTS] Error speaking: $e');
      _isSpeaking = false;
      _currentSpeakingId = null;
      onSpeakingStateChanged?.call(false);
    }
  }

  /// Stop speaking
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
      _currentSpeakingId = null;
      onSpeakingStateChanged?.call(false);
    } catch (e) {
      debugPrint('[TTS] Error stopping: $e');
    }
  }

  /// Pause speaking
  Future<void> pause() async {
    try {
      await _flutterTts.pause();
      _isSpeaking = false;
      onSpeakingStateChanged?.call(false);
    } catch (e) {
      debugPrint('[TTS] Error pausing: $e');
    }
  }

  /// Set the speech rate (0.0 to 1.0)
  Future<void> setSpeechRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
  }

  /// Set the language
  Future<void> setLanguage(String language) async {
    await _flutterTts.setLanguage(language);
  }

  /// Get available languages
  Future<List<String>> getLanguages() async {
    final languages = await _flutterTts.getLanguages;
    return List<String>.from(languages);
  }

  /// Check if speaking a specific message
  bool isSpeakingMessage(String messageId) {
    return _isSpeaking && _currentSpeakingId == messageId;
  }

  /// Dispose resources
  void dispose() {
    stop();
  }
}
