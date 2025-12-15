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
  /// Initialize the speech recognition service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      _isInitialized = await _speechToText.initialize(
        onStatus: (status) {
          debugPrint('[VoiceCommand] Status: $status');
          _isListening = status == 'listening';
          onListeningStateChanged?.call(_isListening);
        },
        onError: (error) {
          debugPrint('[VoiceCommand] Error: ${error.errorMsg}');
          _isListening = false;
          onListeningStateChanged?.call(false);
          onError?.call(error.errorMsg);
        },
      );

      if (_isInitialized) {
        debugPrint('[VoiceCommand] Initialized successfully');
      } else {
        debugPrint('[VoiceCommand] Initialization failed - speech recognition not available');
      }

      return _isInitialized;
    } catch (e) {
      debugPrint('[VoiceCommand] Initialization error: $e');
      return false;
    }
  }

  /// Start listening for voice commands
  Future<void> startListening({
    Duration? listenFor,
    Duration? pauseFor,
  }) async {
    if (!_isInitialized) {
      final success = await initialize();
      if (!success) {
        onError?.call('Speech recognition not available');
        return;
      }
    }

    if (_isListening) {
      await stopListening();
    }

    try {
      await _speechToText.listen(
        onResult: _onSpeechResult,
        listenFor: listenFor ?? const Duration(seconds: 10),
        pauseFor: pauseFor ?? const Duration(seconds: 3),
        localeId: 'en_US',
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      );
      _isListening = true;
      onListeningStateChanged?.call(true);
      debugPrint('[VoiceCommand] Started listening');
    } catch (e) {
      debugPrint('[VoiceCommand] Error starting listening: $e');
      onError?.call('Failed to start listening: $e');
    }
  }



  /// Cancel listening
  Future<void> cancelListening() async {
    await _speechToText.cancel();
    _isListening = false;
    onListeningStateChanged?.call(false);
    debugPrint('[VoiceCommand] Cancelled listening');
  }

  /// Handle speech recognition result
  void _onSpeechResult(SpeechRecognitionResult result) {
    _lastRecognizedWords = result.recognizedWords;
    debugPrint('[VoiceCommand] Recognized: $_lastRecognizedWords (final: ${result.finalResult})');
    
    if (result.finalResult) {
      onResult?.call(_lastRecognizedWords);
    }
  }

  /// Parse the recognized speech into a command
  VoiceCommandResult parseCommand(String speech) {
    final lowerSpeech = speech.toLowerCase().trim();
    debugPrint('[VoiceCommand] Parsing: $lowerSpeech');

    // Navigation commands
    if (_containsAny(lowerSpeech, ['go to', 'navigate to', 'open', 'show me', 'take me to'])) {
      return _parseNavigationCommand(lowerSpeech);
    }

    // Room commands
    if (_containsAny(lowerSpeech, ['room', 'join', 'create', 'initiate', 'leave', 'close'])) {
      return _parseRoomCommand(lowerSpeech);
    }

    // Resource commands
    if (_containsAny(lowerSpeech, ['resource', 'offer', 'request', 'need', 'have'])) {
      return _parseResourceCommand(lowerSpeech);
    }

    // Message commands
    if (_containsAny(lowerSpeech, ['send', 'message', 'say', 'tell', 'broadcast'])) {
      return _parseMessageCommand(lowerSpeech);
    }

    // Emergency commands
    if (_containsAny(lowerSpeech, ['emergency', 'sos', 'help', 'alert'])) {
      return VoiceCommandResult(
        type: VoiceCommandType.roomAction,
        action: 'emergency',
        message: speech,
      );
    }

    return VoiceCommandResult.unknown();
  }

  /// Parse navigation commands
  VoiceCommandResult _parseNavigationCommand(String speech) {
    // Screen mappings
    final screenMappings = {
      'home': 'home',
      'landing': 'home',
      'main': 'home',
      'profile': 'profile',
      'settings': 'profile',
      'my profile': 'profile',
      'resource': 'resources',
      'resources': 'resources',
      'chat': 'chat',
      'room chat': 'chat',
      'messages': 'chat',
      'network': 'network',
      'debug': 'debug',
      'database': 'debug',
      'notifications': 'notifications',
    };

    for (final entry in screenMappings.entries) {
      if (speech.contains(entry.key)) {
        return VoiceCommandResult(
          type: VoiceCommandType.navigate,
          action: 'navigate',
          target: entry.value,
        );
      }
    }

    return VoiceCommandResult(
      type: VoiceCommandType.navigate,
      action: 'navigate',
      isValid: false,
    );
  }

  /// Parse room-related commands
  VoiceCommandResult _parseRoomCommand(String speech) {
    if (_containsAny(speech, ['create', 'initiate', 'start', 'make'])) {
      if (_containsAny(speech, ['room'])) {
        return VoiceCommandResult(
          type: VoiceCommandType.roomAction,
          action: 'create_room',
        );
      }
    }

    if (_containsAny(speech, ['join', 'connect', 'enter'])) {
      if (_containsAny(speech, ['room'])) {
        return VoiceCommandResult(
          type: VoiceCommandType.roomAction,
          action: 'join_room',
        );
      }
    }

    if (_containsAny(speech, ['leave', 'exit', 'quit'])) {
      if (_containsAny(speech, ['room'])) {
        return VoiceCommandResult(
          type: VoiceCommandType.roomAction,
          action: 'leave_room',
        );
      }
    }

    if (_containsAny(speech, ['close', 'end', 'terminate'])) {
      if (_containsAny(speech, ['room'])) {
        return VoiceCommandResult(
          type: VoiceCommandType.roomAction,
          action: 'close_room',
        );
      }
    }

    return VoiceCommandResult(
      type: VoiceCommandType.roomAction,
      action: 'room',
      isValid: false,
    );
  }

  /// Parse resource-related commands
  VoiceCommandResult _parseResourceCommand(String speech) {
    if (_containsAny(speech, ['offer', 'have', 'give', 'provide', 'share'])) {
      return VoiceCommandResult(
        type: VoiceCommandType.resourceAction,
        action: 'offer_resource',
      );
    }

    if (_containsAny(speech, ['request', 'need', 'want', 'require'])) {
      return VoiceCommandResult(
        type: VoiceCommandType.resourceAction,
        action: 'request_resource',
      );
    }

    if (_containsAny(speech, ['my resource', 'my offers', 'my requests'])) {
      return VoiceCommandResult(
        type: VoiceCommandType.resourceAction,
        action: 'my_resources',
      );
    }

    if (_containsAny(speech, ['available', 'see resource', 'show resource'])) {
      return VoiceCommandResult(
        type: VoiceCommandType.resourceAction,
        action: 'available_resources',
      );
    }

    return VoiceCommandResult(
      type: VoiceCommandType.resourceAction,
      action: 'resources',
      isValid: false,
    );
  }

  /// Parse message-related commands
  VoiceCommandResult _parseMessageCommand(String speech) {
    // Extract the message content after command keywords
    String? messageContent;
    
    final patterns = ['send message', 'send a message', 'say', 'tell everyone', 'broadcast'];
    for (final pattern in patterns) {
      if (speech.contains(pattern)) {
        final index = speech.indexOf(pattern) + pattern.length;
        if (index < speech.length) {
          messageContent = speech.substring(index).trim();
        }
        break;
      }
    }

    if (messageContent != null && messageContent.isNotEmpty) {
      return VoiceCommandResult(
        type: VoiceCommandType.messageAction,
        action: 'send_message',
        message: messageContent,
      );
    }

    return VoiceCommandResult(
      type: VoiceCommandType.messageAction,
      action: 'open_chat',
    );
  }

  /// Helper to check if speech contains any of the keywords
  bool _containsAny(String speech, List<String> keywords) {
    return keywords.any((keyword) => speech.contains(keyword));
  }

  /// Get available voice commands for help/instructions
  List<String> getAvailableCommands() {
    return [
      'Navigation:',
      '  "Go to home/profile/resources"',
      '  "Navigate to chat"',
      '  "Open settings"',
      '',
      'Room Actions:',
      '  "Create a room"',
      '  "Join a room"',
      '  "Leave the room"',
      '  "Close the room"',
      '',
      'Resources:',
      '  "Offer a resource"',
      '  "Request a resource"',
      '  "Show my resources"',
      '',
      'Messages:',
      '  "Send a message [your message]"',
      '  "Open chat"',
      '',
      'Emergency:',
      '  "Send emergency alert"',
      '  "SOS"',
    ];
  }


}

