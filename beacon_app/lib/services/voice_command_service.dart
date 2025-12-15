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

