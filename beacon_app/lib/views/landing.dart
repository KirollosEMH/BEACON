import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/notifications_popup.dart';
import '../database/models/notification_model.dart';
import '../database/viewmodels/notification_viewmodel.dart';
import '../database/viewmodels/group_chat_viewmodel.dart';
import '../models/chat_room.dart';
import '../theme/app_theme.dart';
import 'room_create_view.dart';
import 'room_discover_view.dart';
import 'room_list_view.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  bool _hasShownRoomRestoredMessage = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationViewModel>().loadNotifications();
      
      // Check if there's an active room restored from database
      final vm = context.read<GroupChatViewModel>();
      if (!_hasShownRoomRestoredMessage && vm.currentRoom != null && vm.currentRoom!.status == RoomStatus.active) {
        _hasShownRoomRestoredMessage = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Active room "${vm.currentRoom!.name}" restored'),
                ),
              ],
            ),
            backgroundColor: Colors.blue,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'VIEW',
              textColor: Colors.white,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RoomCreateView()),
                );
              },
            ),
          ),
        );
      }
    });
  }

  void _showNotifications() {
    final viewModel = context.read<NotificationViewModel>();
    NotificationsPopup.show(
      context,
      notifications: viewModel.notifications,
      onClearAll: () {
        viewModel.deleteAllNotifications();
        Navigator.pop(context);
      },
      onMarkAsRead: (id) {
        viewModel.markAsRead(id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationViewModel>(
      builder: (context, notificationViewModel, child) {
        return Scaffold(
          backgroundColor: AppTheme.white,
          body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(notificationViewModel),

            // Main Content - Fixed layout (no scrolling)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceXl,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: AppTheme.spaceSm),

                    // BEACON Branding
                    _buildBranding(),

                    const SizedBox(height: AppTheme.spaceSm),

                    // Join Card - Changes based on room state
                    Consumer<GroupChatViewModel>(
                      builder: (context, vm, _) {
                        final hasActiveRoom = vm.currentRoom != null && vm.currentRoom!.status == RoomStatus.active;
                        final isHosting = hasActiveRoom && vm.currentRoom!.isHost;
                        final isParticipant = hasActiveRoom && !vm.currentRoom!.isHost;
                        
                        if (isHosting) {
                          // Host cannot join - show disabled state
                          return Opacity(
                            opacity: 0.5,
                            child: _buildActionCard(
                              title: 'Join',
                              subtitle: 'Hosting Room\n(Cannot Join)',
                              icon: Icons.block,
                              onTap: () {},
                            ),
                          );
                        } else if (isParticipant) {
                          // Participant - show connected room
                          return _buildActionCard(
                            title: 'Connected Room',
                            subtitle: 'In: ${vm.currentRoom!.name}',
                            icon: Icons.check_circle,
                            color: Colors.green,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const GroupChatView(),
                                ),
                              );
                            },
                          );
                        } else {
                          // No room - show normal join
                          return _buildActionCard(
                            title: 'Join',
                            subtitle: 'join an existing emergency\ncommunication',
                            icon: Icons.group_add,
                            onTap: () async {
                              await vm.discoverRooms();
                              if (mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const RoomDiscoverView(searchRange: 150.0),
                                  ),
                                );
                              }
                            },
                          );
                        }
                      },
                    ),

                    const SizedBox(height: AppTheme.spaceMd),

                    // Initiate Card - Changes based on room state
                    Consumer<GroupChatViewModel>(
                      builder: (context, vm, _) {
                        final hasActiveRoom = vm.currentRoom != null && vm.currentRoom!.status == RoomStatus.active;
                        final isHosting = hasActiveRoom && vm.currentRoom!.isHost;
                        final isParticipant = hasActiveRoom && !vm.currentRoom!.isHost;
                        
                        if (isParticipant) {
                          // Participant cannot initiate - show disabled state
                          return Opacity(
                            opacity: 0.5,
                            child: _buildActionCard(
                              title: 'Initiate',
                              subtitle: 'Connected as Participant\n(Cannot Initiate)',
                              icon: Icons.block,
                              onTap: () {},
                            ),
                          );
                        } else if (isHosting) {
                          // Host - show hosting area
                          return _buildActionCard(
                            title: 'Hosting Area',
                            subtitle: 'Room: ${vm.currentRoom!.name}',
                            icon: Icons.wifi_tethering,
                            color: Colors.orange,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const GroupChatView(),
                                ),
                              );
                            },
                          );
                        } else {
                          // No room - show normal initiate
                          return _buildActionCard(
                            title: 'Initiate',
                            subtitle: 'Start a new\\ncommunication',
                            icon: Icons.add,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RoomCreateView(),
                                ),
                              );
                            },
                          );
                        }
                      },
                    ),

                    const SizedBox(height: AppTheme.spaceSm),

                    // Notifications Section (limited to 2)
                    if (notificationViewModel.notifications.isNotEmpty) 
                      _buildNotificationsList(notificationViewModel),

                    // Push remaining content to bottom
                    const Spacer(),
                  ],
                ),
              ),
            ),

            // Bottom hint text - always just above navbar
            Padding(
              padding: const EdgeInsets.only(
                left: AppTheme.spaceXl,
                right: AppTheme.spaceXl,
                bottom: AppTheme.spaceXs,
              ),
              child: Text(
                'Say: "join" or "send: Need assistance"',
                style: AppTheme.caption,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
          ),
          bottomNavigationBar: const BottomNavBar(currentIndex: 0),
        );
      },
    );
  }

  Widget _buildTopBar(NotificationViewModel notificationViewModel) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Row(
        children: [
          // Bell icon with notification badge
          InkWell(
            onTap: _showNotifications,
            borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications,
                    color: AppTheme.white,
                    size: AppTheme.iconMd,
                  ),
                ),
                if (notificationViewModel.unreadCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(AppTheme.spaceXs),
                      decoration: const BoxDecoration(
                        color: AppTheme.accentRed,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Center(
                        child: Text(
                          notificationViewModel.unreadCount > 9 ? '9+' : '${notificationViewModel.unreadCount}',
                          style: const TextStyle(
                            color: AppTheme.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: AppTheme.spaceMd),

          // Nearby Devices info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nearby Devices',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 14,
                      color: AppTheme.mediumGray,
                    ),
                    const SizedBox(width: AppTheme.spaceXs),
                    const Text(
                      '10 Devices',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bell icon (right side)
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            decoration: BoxDecoration(
              color: AppTheme.veryLightGray,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: AppTheme.textPrimary,
              size: AppTheme.iconMd,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spaceXl),
        decoration: AppTheme.cardDecoration,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.pageTitle),
                  const SizedBox(height: AppTheme.spaceSm),
                  Text(subtitle, style: AppTheme.subtitle),
                ],
              ),
            ),

            const SizedBox(width: AppTheme.spaceLg),

            // Icon container
            Container(
              width: 80,
              height: 80,
              decoration: AppTheme.actionIconGradient,
              child: Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: AppTheme.circularIconDecoration(
                    color ?? AppTheme.primaryRed,
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.textPrimary,
                    size: AppTheme.iconLg,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranding() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // BEACON Logo Image
        SizedBox(
          width: AppTheme.iconXxl,
          height: AppTheme.iconXxl,
          child: Image.asset(
            'assets/images/home_icon.png',
            width: AppTheme.iconXxl,
            height: AppTheme.iconXxl,
            errorBuilder: (context, error, stackTrace) {
              // Fallback to icon if image not found
              return Container(
                width: AppTheme.iconXxl,
                height: AppTheme.iconXxl,
                decoration: AppTheme.circularIconDecoration(
                  AppTheme.primaryRed,
                ),
                child: const Icon(
                  Icons.notifications,
                  color: AppTheme.white,
                  size: AppTheme.iconMd,
                ),
              );
            },
          ),
        ),

        const SizedBox(width: AppTheme.spaceMd),

        // BEACON Text
        const Text('BEACON', style: AppTheme.appTitle),
      ],
    );
  }

  Widget _buildNotificationsList(NotificationViewModel viewModel) {
    const maxVisibleNotifications = 2;
    final visibleNotifications = viewModel.notifications
        .take(maxVisibleNotifications)
        .toList();
    final hasMore = viewModel.notifications.length > maxVisibleNotifications;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        const Text(
          'Recent Notifications',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),

        const SizedBox(height: AppTheme.spaceSm),

        // Notifications list (show max 2)
        ...visibleNotifications.map((notification) {
          return _buildNotificationCard(notification);
        }).toList(),

        // Show More button if there are more notifications
        if (hasMore)
          Center(
            child: TextButton.icon(
              onPressed: _showNotifications,
              icon: const Icon(Icons.expand_more, color: AppTheme.primaryRed),
              label: Text(
                'Show ${viewModel.notifications.length - maxVisibleNotifications} More',
                style: const TextStyle(
                  color: AppTheme.primaryRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: notification.isRead == 1
            ? AppTheme.white
            : AppTheme.primaryRed.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.lightGray, width: 1),
      ),
      child: InkWell(
        onTap: () {
          if (notification.isRead == 0) {
            context.read<NotificationViewModel>().markAsRead(notification.id);
          }
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: notification.notificationType.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                notification.notificationType.icon,
                color: notification.notificationType.color,
                size: 20,
              ),
            ),

            const SizedBox(width: AppTheme.spaceMd),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      if (notification.isRead == 0)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryRed,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    notification.message,
                    style: AppTheme.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    _formatTimestamp(notification.dateTime),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.mediumGray,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}
