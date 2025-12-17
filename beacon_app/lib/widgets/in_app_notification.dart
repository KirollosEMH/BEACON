import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../theme/app_theme.dart';
import '../main.dart' show navigatorKey;

/// Types of in-app notifications
enum InAppNotificationType {
  message,
  resourceOffer,
  resourceRequest,
  resourceAccepted,
  joinRequest,
  joinAccepted,
  alert,
  success,
  info,
}

/// Custom in-app notification overlay that matches the app's design
class InAppNotification extends StatefulWidget {
  final String title;
  final String message;
  final InAppNotificationType type;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final Duration duration;

  const InAppNotification({
    super.key,
    required this.title,
    required this.message,
    this.type = InAppNotificationType.info,
    this.onTap,
    this.onDismiss,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<InAppNotification> createState() => _InAppNotificationState();
}

class _InAppNotificationState extends State<InAppNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();

    // Auto dismiss after duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        _dismiss();
      }
    });
  }

  void _dismiss() async {
    await _animationController.reverse();
    widget.onDismiss?.call();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  IconData _getIcon() {
    switch (widget.type) {
      case InAppNotificationType.message:
        return Icons.chat_bubble_rounded;
      case InAppNotificationType.resourceOffer:
        return Icons.volunteer_activism_rounded;
      case InAppNotificationType.resourceRequest:
        return Icons.help_outline_rounded;
      case InAppNotificationType.resourceAccepted:
        return Icons.check_circle_rounded;
      case InAppNotificationType.joinRequest:
        return Icons.person_add_rounded;
      case InAppNotificationType.joinAccepted:
        return Icons.how_to_reg_rounded;
      case InAppNotificationType.alert:
        return Icons.warning_amber_rounded;
      case InAppNotificationType.success:
        return Icons.check_circle_outline_rounded;
      case InAppNotificationType.info:
        return Icons.info_outline_rounded;
    }
  }

  Color _getIconColor() {
    switch (widget.type) {
      case InAppNotificationType.message:
        return AppTheme.info;
      case InAppNotificationType.resourceOffer:
        return AppTheme.success;
      case InAppNotificationType.resourceRequest:
        return AppTheme.warning;
      case InAppNotificationType.resourceAccepted:
        return AppTheme.success;
      case InAppNotificationType.joinRequest:
        return AppTheme.primaryRed;
      case InAppNotificationType.joinAccepted:
        return AppTheme.success;
      case InAppNotificationType.alert:
        return AppTheme.error;
      case InAppNotificationType.success:
        return AppTheme.success;
      case InAppNotificationType.info:
        return AppTheme.info;
    }
  }

  Color _getBackgroundGradientStart() {
    switch (widget.type) {
      case InAppNotificationType.alert:
        return AppTheme.error.withOpacity(0.1);
      case InAppNotificationType.success:
      case InAppNotificationType.resourceAccepted:
      case InAppNotificationType.joinAccepted:
        return AppTheme.success.withOpacity(0.1);
      case InAppNotificationType.resourceOffer:
        return AppTheme.success.withOpacity(0.08);
      case InAppNotificationType.resourceRequest:
        return AppTheme.warning.withOpacity(0.08);
      default:
        return AppTheme.primaryRed.withOpacity(0.08);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Dismissible(
          key: UniqueKey(),
          direction: DismissDirection.up,
          onDismissed: (_) => widget.onDismiss?.call(),
          child: GestureDetector(
            onTap: () {
              widget.onTap?.call();
              _dismiss();
            },
            child: Container(
              margin: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: AppTheme.spaceSm,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _getBackgroundGradientStart(),
                    AppTheme.white,
                  ],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: _getIconColor().withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: _getIconColor().withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                child: Material(
                  color: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceMd),
                    child: Row(
                      children: [
                        // Icon container
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _getIconColor().withOpacity(0.15),
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          child: Icon(
                            _getIcon(),
                            color: _getIconColor(),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spaceMd),
                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.message,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Close button
                        GestureDetector(
                          onTap: _dismiss,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.close,
                              size: 18,
                              color: AppTheme.textHint,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Service to show in-app notifications
class InAppNotificationService {
  static OverlayEntry? _currentEntry;
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _soundsAvailable = true;
  
  // Sound file paths (using asset source)
  // Add your own sound files to assets/sounds/ folder:
  // - alert.mp3 (for emergency alerts - use an urgent/alarm sound)
  // - message.mp3 (for messages and requests - use a gentle notification sound)
  // - success.mp3 (for success notifications - use a positive chime)
  static const String _alertSoundAsset = 'sounds/alert.mp3';
  static const String _messageSoundAsset = 'sounds/message.mp3';
  static const String _successSoundAsset = 'sounds/success.mp3';

  /// Play notification sound based on type
  /// Falls back to haptic feedback if sound files are not available
  static Future<void> _playSound(InAppNotificationType type) async {
    // Always provide haptic feedback
    switch (type) {
      case InAppNotificationType.alert:
        HapticFeedback.heavyImpact();
        break;
      case InAppNotificationType.success:
      case InAppNotificationType.resourceAccepted:
      case InAppNotificationType.joinAccepted:
        HapticFeedback.mediumImpact();
        break;
      default:
        HapticFeedback.lightImpact();
    }
    
    // Try to play sound if available
    if (!_soundsAvailable) return;
    
    try {
      String? soundAsset;
      
      switch (type) {
        case InAppNotificationType.alert:
          soundAsset = _alertSoundAsset;
          break;
        case InAppNotificationType.message:
        case InAppNotificationType.joinRequest:
        case InAppNotificationType.resourceRequest:
          soundAsset = _messageSoundAsset;
          break;
        case InAppNotificationType.success:
        case InAppNotificationType.resourceAccepted:
        case InAppNotificationType.joinAccepted:
        case InAppNotificationType.resourceOffer:
          soundAsset = _successSoundAsset;
          break;
        case InAppNotificationType.info:
          soundAsset = _messageSoundAsset;
          break;
      }
      
      if (soundAsset != null) {
        await _audioPlayer.stop();
        await _audioPlayer.play(AssetSource(soundAsset));
      }
    } catch (e) {
      debugPrint('[InAppNotification] Sound not available, using haptic feedback only: $e');
      _soundsAvailable = false; // Don't try again for this session
    }
  }

  /// Show an in-app notification using provided context
  static void show(
    BuildContext context, {
    required String title,
    required String message,
    InAppNotificationType type = InAppNotificationType.info,
    VoidCallback? onTap,
    Duration duration = const Duration(seconds: 4),
    bool playSound = true,
  }) {
    // Dismiss any existing notification
    dismiss();

    final overlay = Overlay.of(context);
    
    // Play sound
    if (playSound) {
      _playSound(type);
    }

    _currentEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 8,
        left: 0,
        right: 0,
        child: SafeArea(
          bottom: false,
          child: InAppNotification(
            title: title,
            message: message,
            type: type,
            onTap: onTap,
            onDismiss: dismiss,
            duration: duration,
          ),
        ),
      ),
    );

    overlay.insert(_currentEntry!);
  }
  
  /// Show an in-app notification using the global navigator (works from anywhere)
  static void showGlobal({
    required String title,
    required String message,
    InAppNotificationType type = InAppNotificationType.info,
    VoidCallback? onTap,
    Duration duration = const Duration(seconds: 4),
    bool playSound = true,
  }) {
    // Dismiss any existing notification
    dismiss();
    
    // Get overlay directly from navigator state
    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) {
      debugPrint('[InAppNotification] No overlay available from navigator');
      return;
    }
    
    // Play sound
    if (playSound) {
      _playSound(type);
    }

    _currentEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 8,
        left: 0,
        right: 0,
        child: SafeArea(
          bottom: false,
          child: InAppNotification(
            title: title,
            message: message,
            type: type,
            onTap: onTap,
            onDismiss: dismiss,
            duration: duration,
          ),
        ),
      ),
    );

    overlay.insert(_currentEntry!);
    debugPrint('[InAppNotification] Showing global notification: $title');
  }

  /// Dismiss the current notification
  static void dismiss() {
    _currentEntry?.remove();
    _currentEntry = null;
  }

  // Convenience methods for specific notification types

  static void showMessage(
    BuildContext context, {
    required String senderName,
    required String message,
    VoidCallback? onTap,
  }) {
    show(
      context,
      title: senderName,
      message: message,
      type: InAppNotificationType.message,
      onTap: onTap,
    );
  }

  static void showResourceOffer(
    BuildContext context, {
    required String offererName,
    required String resource,
    VoidCallback? onTap,
  }) {
    show(
      context,
      title: '🎁 Resource Offered',
      message: '$offererName is offering: $resource',
      type: InAppNotificationType.resourceOffer,
      onTap: onTap,
    );
  }

  static void showResourceRequest(
    BuildContext context, {
    required String requesterName,
    required String resource,
    VoidCallback? onTap,
  }) {
    show(
      context,
      title: '🆘 Resource Needed',
      message: '$requesterName needs: $resource',
      type: InAppNotificationType.resourceRequest,
      onTap: onTap,
    );
  }

  static void showResourceAccepted(
    BuildContext context, {
    required String accepterName,
    required String resource,
    VoidCallback? onTap,
  }) {
    show(
      context,
      title: '✅ Resource Accepted',
      message: '$accepterName accepted your $resource offer',
      type: InAppNotificationType.resourceAccepted,
      onTap: onTap,
    );
  }

  static void showJoinRequest(
    BuildContext context, {
    required String guestName,
    required String roomName,
    VoidCallback? onTap,
  }) {
    show(
      context,
      title: '📥 Join Request',
      message: '$guestName wants to join $roomName',
      type: InAppNotificationType.joinRequest,
      onTap: onTap,
    );
  }

  static void showJoinAccepted(
    BuildContext context, {
    required String roomName,
    VoidCallback? onTap,
  }) {
    show(
      context,
      title: '✅ Joined Room',
      message: 'You have been accepted to join $roomName',
      type: InAppNotificationType.joinAccepted,
      onTap: onTap,
    );
  }

  static void showAlert(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onTap,
  }) {
    show(
      context,
      title: title,
      message: message,
      type: InAppNotificationType.alert,
      onTap: onTap,
      duration: const Duration(seconds: 6),
    );
  }

  static void showSuccess(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onTap,
  }) {
    show(
      context,
      title: title,
      message: message,
      type: InAppNotificationType.success,
      onTap: onTap,
    );
  }
}
