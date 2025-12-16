import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import '../theme/app_theme.dart';
import '../services/voice_message_service.dart';
import '../services/text_to_speech_service.dart';
import '../database/viewmodels/room_viewmodel.dart';

/// Widget to display a voice message bubble with playback controls
class VoiceMessageBubble extends StatefulWidget {
  final ChatMessage message;
  
  const VoiceMessageBubble({
    super.key,
    required this.message,
  });

  @override
  State<VoiceMessageBubble> createState() => _VoiceMessageBubbleState();
}

class _VoiceMessageBubbleState extends State<VoiceMessageBubble> {
  // Each bubble has its own player
  late AudioPlayer _player;
  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  String? _tempFilePath;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _totalDuration = Duration(seconds: widget.message.audioDuration ?? 0);
    _setupPlayer();
  }

  void _setupPlayer() {
    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _currentPosition = Duration.zero;
        });
      }
    });

    _player.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() => _currentPosition = position);
      }
    });

    _player.onDurationChanged.listen((duration) {
      if (mounted && duration.inSeconds > 0) {
        setState(() => _totalDuration = duration);
      }
    });
  }

  Future<void> _togglePlayback() async {
    try {
      if (_isPlaying) {
        await _player.pause();
        setState(() => _isPlaying = false);
      } else {
        // If we have audio data but no path, save to temp file first
        if (widget.message.audioPath == null && widget.message.audioData != null) {
          if (_tempFilePath == null) {
            final directory = await getTemporaryDirectory();
            final timestamp = DateTime.now().millisecondsSinceEpoch;
            _tempFilePath = '${directory.path}/voice_${timestamp}.m4a';
            final file = File(_tempFilePath!);
            await file.writeAsBytes(widget.message.audioData!);
          }
          await _player.play(DeviceFileSource(_tempFilePath!));
        } else if (widget.message.audioPath != null) {
          await _player.play(DeviceFileSource(widget.message.audioPath!));
        }
        setState(() => _isPlaying = true);
      }
    } catch (e) {
      debugPrint('[VoiceMessageBubble] Playback error: $e');
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSent = widget.message.isSent;
    final bgColor = isSent ? AppTheme.primaryRed : AppTheme.veryLightGray;
    final textColor = isSent ? AppTheme.white : AppTheme.textPrimary;
    final iconColor = isSent ? AppTheme.white : AppTheme.primaryRed;
    
    final progress = _totalDuration.inMilliseconds > 0
        ? _currentPosition.inMilliseconds / _totalDuration.inMilliseconds
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceMd,
        vertical: AppTheme.spaceSm,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(isSent ? 20 : 4),
          bottomRight: Radius.circular(isSent ? 4 : 20),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play/Pause button
          GestureDetector(
            onTap: _togglePlayback,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSent 
                    ? AppTheme.white.withOpacity(0.2) 
                    : AppTheme.primaryRed.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                color: iconColor,
                size: 28,
              ),
            ),
          ),
          
          const SizedBox(width: AppTheme.spaceMd),
          
          // Waveform and progress
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Waveform visualization
                Container(
                  height: 30,
                  child: CustomPaint(
                    painter: _WaveformPainter(
                      progress: progress,
                      waveColor: isSent 
                          ? AppTheme.white.withOpacity(0.5)
                          : AppTheme.primaryRed.withOpacity(0.3),
                      progressColor: iconColor,
                    ),
                    size: Size.infinite,
                  ),
                ),
                
                const SizedBox(height: 4),
                
                // Duration text
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isPlaying 
                          ? '${_formatDuration(_currentPosition)} / ${_formatDuration(_totalDuration)}'
                          : _formatDuration(_totalDuration),
                      style: TextStyle(
                        fontSize: 11,
                        color: textColor.withOpacity(0.7),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mic,
                          size: 12,
                          color: textColor.withOpacity(0.7),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          'Voice',
                          style: TextStyle(
                            fontSize: 10,
                            color: textColor.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for waveform visualization
class _WaveformPainter extends CustomPainter {
  final double progress;
  final Color waveColor;
  final Color progressColor;

  _WaveformPainter({
    required this.progress,
    required this.waveColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = 3.0;
    final spacing = 3.0;
    final totalWidth = barWidth + spacing;
    final barCount = (size.width / totalWidth).floor();
    
    // Generate some pseudo-random heights for the waveform bars
    final heights = List.generate(barCount, (index) {
      // Create a pattern that looks like audio waveform
      final seed = index * 13 + 7;
      return (((seed * 31) % 100) / 100) * size.height * 0.8 + size.height * 0.2;
    });

    for (int i = 0; i < barCount; i++) {
      final x = i * totalWidth;
      final barHeight = heights[i];
      final top = (size.height - barHeight) / 2;
      
      final isPlayed = (i / barCount) <= progress;
      
      final paint = Paint()
        ..color = isPlayed ? progressColor : waveColor
        ..style = PaintingStyle.fill;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, top, barWidth, barHeight),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Widget for recording voice messages
class VoiceRecorderWidget extends StatefulWidget {
  final Function(String path, int duration) onRecordingComplete;
  final VoidCallback onCancel;

  const VoiceRecorderWidget({
    super.key,
    required this.onRecordingComplete,
    required this.onCancel,
  });

  @override
  State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget>
    with SingleTickerProviderStateMixin {
  final VoiceMessageService _voiceService = VoiceMessageService();
  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _setupCallbacks();
    _startRecording();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
  }

  void _setupCallbacks() {
    _voiceService.onRecordingStateChanged = (isRecording) {
      if (mounted) {
        setState(() => _isRecording = isRecording);
      }
    };

    _voiceService.onRecordingDuration = (duration) {
      if (mounted) {
        setState(() => _recordingDuration = duration);
      }
    };
  }

  Future<void> _startRecording() async {
    await _voiceService.initialize();
    final success = await _voiceService.startRecording();
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not start recording. Check microphone permission.'),
          backgroundColor: AppTheme.error,
        ),
      );
      widget.onCancel();
    }
  }

  Future<void> _stopAndSend() async {
    final result = await _voiceService.stopRecording();
    if (result != null) {
      widget.onRecordingComplete(result.path, result.durationSeconds);
    } else {
      widget.onCancel();
    }
  }

  Future<void> _cancelRecording() async {
    await _voiceService.cancelRecording();
    widget.onCancel();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceMd,
        vertical: AppTheme.spaceSm,
      ),
      decoration: BoxDecoration(
        color: AppTheme.primaryRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppTheme.primaryRed.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          // Cancel button
          IconButton(
            onPressed: _cancelRecording,
            icon: const Icon(Icons.close, color: AppTheme.error),
            tooltip: 'Cancel',
          ),
          
          // Recording indicator
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _isRecording ? _pulseAnimation.value : 1.0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: AppTheme.error,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(width: AppTheme.spaceMd),
          
          // Duration
          Expanded(
            child: Text(
              _formatDuration(_recordingDuration),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryRed,
              ),
            ),
          ),
          
          // Recording text
          const Text(
            'Recording...',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          
          const SizedBox(width: AppTheme.spaceMd),
          
          // Send button
          Container(
            decoration: const BoxDecoration(
              color: AppTheme.primaryRed,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: _stopAndSend,
              icon: const Icon(Icons.send, color: AppTheme.white),
              tooltip: 'Send voice message',
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget for text-to-speech button on text messages
class TextToSpeechButton extends StatefulWidget {
  final String text;
  final String messageId;
  final Color iconColor;
  final Color backgroundColor;

  const TextToSpeechButton({
    super.key,
    required this.text,
    required this.messageId,
    required this.iconColor,
    required this.backgroundColor,
  });

  @override
  State<TextToSpeechButton> createState() => _TextToSpeechButtonState();
}

class _TextToSpeechButtonState extends State<TextToSpeechButton> {
  final TextToSpeechService _ttsService = TextToSpeechService();
  bool _isSpeaking = false;
  
  // Store callback to update this specific widget
  late Function(bool) _speakingCallback;

  @override
  void initState() {
    super.initState();
    _speakingCallback = (isSpeaking) {
      if (mounted) {
        // Reset our local state - either we're speaking this message or not
        if (_ttsService.currentSpeakingId == widget.messageId) {
          setState(() => _isSpeaking = isSpeaking);
        } else if (!isSpeaking && _isSpeaking) {
          // TTS stopped speaking something else, reset our state too
          setState(() => _isSpeaking = false);
        }
      }
    };
    _ttsService.onSpeakingStateChanged = _speakingCallback;
  }

  Future<void> _toggleSpeech() async {
    if (_isSpeaking) {
      await _ttsService.stop();
      setState(() => _isSpeaking = false);
    } else {
      // Always reset state first
      setState(() => _isSpeaking = true);
      await _ttsService.speak(widget.text, messageId: widget.messageId);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if this specific message is currently being spoken
    final isCurrentlySpeaking = _ttsService.isSpeakingMessage(widget.messageId);
    
    return GestureDetector(
      onTap: _toggleSpeech,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isCurrentlySpeaking || _isSpeaking ? Icons.stop : Icons.volume_up,
          color: widget.iconColor,
          size: 16,
        ),
      ),
    );
  }
}
