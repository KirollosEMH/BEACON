import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../views/landing.dart';
import '../views/resources.dart';
import '../views/profile.dart';
import '../views/room_chat.dart';
import '../views/create_room.dart';
import '../views/debug_database.dart';
import '../views/my_resources_screen.dart';
import '../views/available_resources_screen.dart';
import '../services/voice_command_service.dart';
import '../widgets/voice_command_dialog.dart';
import '../database/viewmodels/room_viewmodel.dart';
import '../database/viewmodels/notification_viewmodel.dart';
import '../theme/app_theme.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;

  const BottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    // Watch for unread notification count changes
    final unreadCount = context.watch<NotificationViewModel>().unreadCount;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItemWithImage(
                context: context,
                imagePath: 'assets/images/home_icon.png',
                label: 'Home',
                index: 0,
                isActive: currentIndex == 0,
                hasNotificationDot: unreadCount > 0,
                onTap: () {
                  if (currentIndex != 0) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LandingPage(),
                      ),
                    );
                  }
                },
              ),
              _buildNavItem(
                context: context,
                icon: Icons.library_books,
                label: 'Resources',
                index: 1,
                isActive: currentIndex == 1,
                onTap: () {
                  if (currentIndex != 1) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ResourcesScreen(),
                      ),
                    );
                  }
                },
              ),
              _buildNavItem(
                context: context,
                icon: Icons.person_outline,
                label: 'Profile',
                index: 2,
                isActive: currentIndex == 2,
                onTap: () {
                  if (currentIndex != 2) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(),
                      ),
                    );
                  }
                },
              ),
              _buildMicButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required int index,
    required bool isActive,
    required VoidCallback onTap,
    bool hasNotificationDot = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                Icon(
                  icon,
                  color: isActive ? Colors.red[400] : Colors.grey[700],
                  size: 28,
                ),
                if (hasNotificationDot)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isActive ? Colors.red[400] : Colors.grey[700],
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItemWithImage({
    required BuildContext context,
    required String imagePath,
    required String label,
    required int index,
    required bool isActive,
    required VoidCallback onTap,
    bool hasNotificationDot = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                SizedBox(
                  width: 28,
                  height: 28,
                  child: Image.asset(
                    imagePath,
                    width: 28,
                    height: 28,
                    color: isActive ? Colors.red[400] : Colors.grey[700],
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback to icon if image not found
                      return Icon(
                        Icons.notifications,
                        color: isActive ? Colors.red[400] : Colors.grey[700],
                        size: 28,
                      );
                    },
                  ),
                ),
                if (hasNotificationDot)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isActive ? Colors.red[400] : Colors.grey[700],
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMicButton(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.red[400],
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: const Icon(Icons.mic, color: Colors.white, size: 28),
        onPressed: () => _showVoiceCommandDialog(context),
      ),
    );
  }

  /// Show voice command dialog
  void _showVoiceCommandDialog(BuildContext context) {
    VoiceCommandDialog.show(
      context,
      onCommand: (result) => _handleVoiceCommand(context, result),
    );
  }

  /// Handle voice command result
  void _handleVoiceCommand(BuildContext context, VoiceCommandResult result) {
    debugPrint('[VoiceNav] Command: ${result.type} - ${result.action} - ${result.target}');

    switch (result.type) {
      case VoiceCommandType.navigate:
        _handleNavigationCommand(context, result);
        break;
      case VoiceCommandType.roomAction:
        _handleRoomCommand(context, result);
        break;
      case VoiceCommandType.resourceAction:
        _handleResourceCommand(context, result);
        break;
      case VoiceCommandType.messageAction:
        _handleMessageCommand(context, result);
        break;
      case VoiceCommandType.unknown:
        _showFeedback(context, 'Command not recognized', isError: true);
        break;
    }
  }

  /// Handle navigation commands
  void _handleNavigationCommand(BuildContext context, VoiceCommandResult result) {
    final target = result.target;
    
    Widget? targetScreen;
    String? feedbackMessage;

    switch (target) {
      case 'home':
        targetScreen = const LandingPage();
        feedbackMessage = 'Navigating to Home';
        break;
      case 'profile':
        targetScreen = const ProfilePage();
        feedbackMessage = 'Navigating to Profile';
        break;
      case 'resources':
        targetScreen = const ResourcesScreen();
        feedbackMessage = 'Navigating to Resources';
        break;
      case 'chat':
        final roomVM = Provider.of<RoomViewModel>(context, listen: false);
        if (roomVM.isRoomActive) {
          targetScreen = const RoomChatScreen();
          feedbackMessage = 'Opening Room Chat';
        } else {
          _showFeedback(context, 'Join a room first to access chat', isError: true);
          return;
        }
        break;
      case 'debug':
        targetScreen = const DebugDatabaseScreen();
        feedbackMessage = 'Opening Debug Database';
        break;
      default:
        _showFeedback(context, 'Unknown destination: $target', isError: true);
        return;
    }

    if (targetScreen != null) {
      _showFeedback(context, feedbackMessage!);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => targetScreen!),
      );
    }
  }

  /// Handle room-related commands
  void _handleRoomCommand(BuildContext context, VoiceCommandResult result) {
    final roomVM = Provider.of<RoomViewModel>(context, listen: false);

    switch (result.action) {
      case 'create_room':
        _showFeedback(context, 'Opening Create Room');
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreateRoomScreen()),
        );
        break;
        
      case 'join_room':
        _showFeedback(context, 'Opening Join Room');
        // Navigate to landing page where join room is available
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LandingPage()),
        );
        // Show a snackbar hint
        Future.delayed(const Duration(milliseconds: 500), () {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tap "Join Room" to discover available rooms'),
                duration: Duration(seconds: 3),
              ),
            );
          }
        });
        break;
        
      case 'leave_room':
        if (!roomVM.isRoomActive) {
          _showFeedback(context, 'You are not in a room', isError: true);
          return;
        }
        if (roomVM.isHost) {
          _showFeedback(context, 'As host, use "close room" instead', isError: true);
          return;
        }
        roomVM.leaveRoom();
        _showFeedback(context, 'Left the room');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LandingPage()),
        );
        break;
        
      case 'close_room':
        if (!roomVM.isRoomActive) {
          _showFeedback(context, 'You are not in a room', isError: true);
          return;
        }
        if (!roomVM.isHost) {
          _showFeedback(context, 'Only the host can close the room', isError: true);
          return;
        }
        roomVM.closeRoom();
        _showFeedback(context, 'Room closed');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LandingPage()),
        );
        break;
        
      case 'emergency':
        if (!roomVM.isRoomActive) {
          _showFeedback(context, 'Join a room first to send emergency alerts', isError: true);
          return;
        }
        // Send emergency alert
        final userName = roomVM.currentUserName ?? 'User';
        roomVM.sendEmergencyAlert(result.message ?? 'Emergency!', userName);
        _showFeedback(context, '🚨 Emergency alert sent!');
        break;
        
      default:
        _showFeedback(context, 'Unknown room command', isError: true);
    }
  }

  /// Handle resource-related commands
  void _handleResourceCommand(BuildContext context, VoiceCommandResult result) {
    final roomVM = Provider.of<RoomViewModel>(context, listen: false);

    switch (result.action) {
      case 'offer_resource':
        if (!roomVM.isRoomActive) {
          _showFeedback(context, 'Join a room first to offer resources', isError: true);
          return;
        }
        _showFeedback(context, 'Opening Resources - Select category to offer');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ResourcesScreen()),
        );
        break;
        
      case 'request_resource':
        if (!roomVM.isRoomActive) {
          _showFeedback(context, 'Join a room first to request resources', isError: true);
          return;
        }
        _showFeedback(context, 'Opening Resources - Select category to request');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ResourcesScreen()),
        );
        break;
        
      case 'my_resources':
        if (!roomVM.isRoomActive) {
          _showFeedback(context, 'Join a room first to view your resources', isError: true);
          return;
        }
        _showFeedback(context, 'Opening My Resources');
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MyResourcesScreen()),
        );
        break;
        
      case 'available_resources':
        if (!roomVM.isRoomActive) {
          _showFeedback(context, 'Join a room first to view available resources', isError: true);
          return;
        }
        _showFeedback(context, 'Opening Available Resources');
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AvailableResourcesScreen()),
        );
        break;
        
      default:
        _showFeedback(context, 'Navigating to Resources');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ResourcesScreen()),
        );
    }
  }

  /// Handle message-related commands
  void _handleMessageCommand(BuildContext context, VoiceCommandResult result) {
    final roomVM = Provider.of<RoomViewModel>(context, listen: false);

    if (!roomVM.isRoomActive) {
      _showFeedback(context, 'Join a room first to send messages', isError: true);
      return;
    }

    switch (result.action) {
      case 'send_message':
        if (result.message != null && result.message!.isNotEmpty) {
          // Send the message directly
          roomVM.sendMessage(result.message!);
          _showFeedback(context, 'Message sent: "${result.message}"');
        } else {
          // Open chat screen
          _showFeedback(context, 'Opening Chat');
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RoomChatScreen()),
          );
        }
        break;
        
      case 'open_chat':
        _showFeedback(context, 'Opening Chat');
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RoomChatScreen()),
        );
        break;
        
      default:
        _showFeedback(context, 'Opening Chat');
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RoomChatScreen()),
        );
    }
  }

  /// Show feedback snackbar
  void _showFeedback(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? AppTheme.error : AppTheme.success,
        duration: Duration(seconds: isError ? 3 : 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}
