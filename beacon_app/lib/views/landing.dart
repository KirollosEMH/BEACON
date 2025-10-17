import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/notifications_popup.dart';
import '../models/notification_item.dart';
import '../theme/app_theme.dart';
import 'network.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  // Sample notifications - Replace with actual data from your backend
  List<NotificationItem> notifications = [
    NotificationItem(
      id: '1',
      title: 'Emergency Alert',
      message: 'New emergency communication initiated in your area',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      type: NotificationType.emergency,
      isRead: false,
    ),
    NotificationItem(
      id: '2',
      title: 'New Device Connected',
      message: '3 new devices joined the network',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      type: NotificationType.device,
      isRead: false,
    ),
    NotificationItem(
      id: '3',
      title: 'System Update',
      message: 'BEACON app has been updated to version 2.0',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      type: NotificationType.info,
      isRead: true,
    ),
  ];

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  void _showNotifications() {
    NotificationsPopup.show(
      context,
      notifications: notifications,
      onClearAll: () {
        setState(() {
          notifications.clear();
        });
        Navigator.pop(context);
      },
      onMarkAsRead: (id) {
        setState(() {
          final index = notifications.indexWhere((n) => n.id == id);
          if (index != -1) {
            notifications[index] = notifications[index].copyWith(isRead: true);
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),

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

                    // Join Card
                    _buildActionCard(
                      title: 'Join',
                      subtitle: 'join an existing emergency\ncommunication',
                      icon: Icons.group_add,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NetworkScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: AppTheme.spaceMd),

                    // Initiate Card
                    _buildActionCard(
                      title: 'Initiate',
                      subtitle: 'Start a new\ncommunication',
                      icon: Icons.add,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NetworkScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: AppTheme.spaceSm),

                    // Notifications Section (limited to 2)
                    if (notifications.isNotEmpty) _buildNotificationsList(),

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
  }

  Widget _buildTopBar() {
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
                if (unreadCount > 0)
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
                          unreadCount > 9 ? '9+' : '$unreadCount',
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
                    AppTheme.primaryRed,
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

  Widget _buildNotificationsList() {
    const maxVisibleNotifications = 2;
    final visibleNotifications = notifications
        .take(maxVisibleNotifications)
        .toList();
    final hasMore = notifications.length > maxVisibleNotifications;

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
                'Show ${notifications.length - maxVisibleNotifications} More',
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

  Widget _buildNotificationCard(NotificationItem notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: notification.isRead
            ? AppTheme.white
            : AppTheme.primaryRed.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.lightGray, width: 1),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            final index = notifications.indexWhere(
              (n) => n.id == notification.id,
            );
            if (index != -1) {
              notifications[index] = notifications[index].copyWith(
                isRead: true,
              );
            }
          });
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getNotificationColor(
                  notification.type,
                ).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getNotificationIcon(notification.type),
                color: _getNotificationColor(notification.type),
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
                      if (!notification.isRead)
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
                    _formatTimestamp(notification.timestamp),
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

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.emergency:
        return Icons.warning;
      case NotificationType.alert:
        return Icons.error_outline;
      case NotificationType.info:
        return Icons.info_outline;
      case NotificationType.device:
        return Icons.devices;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.emergency:
        return AppTheme.accentRed;
      case NotificationType.alert:
        return Colors.orange;
      case NotificationType.info:
        return Colors.blue;
      case NotificationType.device:
        return Colors.green;
    }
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
