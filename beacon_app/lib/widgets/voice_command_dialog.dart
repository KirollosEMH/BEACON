import 'package:flutter/material.dart';
import '../services/voice_command_service.dart';
import '../theme/app_theme.dart';

/// Dialog widget for voice command listening
class VoiceCommandDialog extends StatefulWidget {
  final Function(VoiceCommandResult) onCommand;
  final VoidCallback? onDismiss;

  const VoiceCommandDialog({
    super.key,
    required this.onCommand,
    this.onDismiss,
  });

  @override
  State<VoiceCommandDialog> createState() => _VoiceCommandDialogState();

  /// Show the voice command dialog
  static Future<void> show(
    BuildContext context, {
    required Function(VoiceCommandResult) onCommand,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (context) => VoiceCommandDialog(
        onCommand: (result) {
          Navigator.of(context).pop();
          onCommand(result);
        },
        onDismiss: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _VoiceCommandDialogState extends State<VoiceCommandDialog>
    with SingleTickerProviderStateMixin {
  final VoiceCommandService _voiceService = VoiceCommandService();
  
  bool _isListening = false;
  bool _isInitializing = true;
  String _recognizedText = '';
  String _statusText = 'Initializing...';
  String? _errorText;
  bool _showHelp = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeVoiceService();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
  }

  Future<void> _initializeVoiceService() async {
    _voiceService.onResult = (text) {
      setState(() {
        _recognizedText = text;
        _statusText = 'Processing...';
      });
      _processCommand(text);
    };

    _voiceService.onListeningStateChanged = (isListening) {
      setState(() {
        _isListening = isListening;
        if (isListening) {
          _statusText = 'Listening...';
          _errorText = null;
        }
      });
    };

    _voiceService.onError = (error) {
      setState(() {
        _errorText = error;
        _statusText = 'Error occurred';
        _isListening = false;
      });
    };

    final success = await _voiceService.initialize();
    
    if (mounted) {
      setState(() {
        _isInitializing = false;
        if (success) {
          _statusText = 'Tap to speak';
        } else {
          _errorText = 'Speech recognition not available';
          _statusText = 'Not available';
        }
      });

      if (success) {
        // Auto-start listening
        _startListening();
      }
    }
  }

  Future<void> _startListening() async {
    setState(() {
      _recognizedText = '';
      _errorText = null;
    });
    await _voiceService.startListening();
  }

  Future<void> _stopListening() async {
    await _voiceService.stopListening();
  }

  void _processCommand(String text) {
    final result = _voiceService.parseCommand(text);
    
    if (result.isValid) {
      widget.onCommand(result);
    } else {
      setState(() {
        _statusText = 'Command not recognized';
        _errorText = 'Try saying: "Go to profile" or "Create a room"';
      });
      
      // Allow retry after delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _statusText = 'Tap to try again';
            _errorText = null;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _voiceService.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryRed, AppTheme.primaryRed.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.mic, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Voice Command',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _showHelp ? Icons.close : Icons.help_outline,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      setState(() => _showHelp = !_showHelp);
                    },
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: _showHelp ? _buildHelpContent() : _buildListeningContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListeningContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Mic button with pulse animation
        GestureDetector(
          onTap: _isInitializing
              ? null
              : (_isListening ? _stopListening : _startListening),
          child: AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _isListening ? _pulseAnimation.value : 1.0,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isListening
                        ? AppTheme.primaryRed
                        : _errorText != null
                            ? AppTheme.error.withOpacity(0.2)
                            : AppTheme.primaryRed.withOpacity(0.1),
                    boxShadow: _isListening
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryRed.withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    _isListening
                        ? Icons.mic
                        : _errorText != null
                            ? Icons.mic_off
                            : Icons.mic_none,
                    size: 48,
                    color: _isListening
                        ? Colors.white
                        : _errorText != null
                            ? AppTheme.error
                            : AppTheme.primaryRed,
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        // Status text
        Text(
          _statusText,
          style: TextStyle(
            fontSize: 16,
            color: _errorText != null ? AppTheme.error : AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),

        // Recognized text
        if (_recognizedText.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.veryLightGray,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '"$_recognizedText"',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],

        // Error text
        if (_errorText != null) ...[
          const SizedBox(height: 12),
          Text(
            _errorText!,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: 24),

        // Cancel button
        TextButton(
          onPressed: widget.onDismiss,
          child: const Text(
            'Cancel',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHelpContent() {
    final commands = _voiceService.getAvailableCommands();
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available Commands',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          constraints: const BoxConstraints(maxHeight: 300),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: commands.map((cmd) {
                if (cmd.isEmpty) {
                  return const SizedBox(height: 8);
                }
                if (!cmd.startsWith('  ')) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: Text(
                      cmd,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryRed,
                      ),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(
                    cmd.trim(),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton(
            onPressed: widget.onDismiss,
            child: const Text('Close'),
          ),
        ),
      ],
    );
  }
}
