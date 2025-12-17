import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/notifications_popup.dart';
import '../widgets/in_app_notification.dart';
import '../database/models/notification_model.dart';
import '../database/viewmodels/notification_viewmodel.dart';
import '../database/viewmodels/user_viewmodel.dart';
import '../database/viewmodels/room_viewmodel.dart';
import '../theme/app_theme.dart';
import 'network.dart';
import 'create_room.dart';
import 'room_chat.dart';
import 'profile.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationViewModel>().loadNotifications();
      context.read<UserViewModel>().loadUser();
      
      // Set NotificationViewModel in RoomViewModel
      final notificationViewModel = context.read<NotificationViewModel>();
      final roomViewModel = context.read<RoomViewModel>();
      roomViewModel.setNotificationViewModel(notificationViewModel);
      
      // Set in-app notification callback
      roomViewModel.setInAppNotificationCallback(({
        required String title,
        required String message,
        required InAppNotificationType type,
        VoidCallback? onTap,
      }) {
        if (mounted) {
          InAppNotificationService.show(
            context,
            title: title,
            message: message,
            type: type,
            onTap: onTap,
          );
        } else {
          // Use global notification when this page is not mounted (user navigated away)
          InAppNotificationService.showGlobal(
            title: title,
            message: message,
            type: type,
            onTap: onTap,
          );
        }
      });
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

  void _showAlertDialog() {
    final TextEditingController alertController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning, color: AppTheme.error),
            const SizedBox(width: AppTheme.spaceMd),
            Expanded(
              child: const Text(
                'Send Emergency Alert',
                maxLines: 2,
                overflow: TextOverflow.visible,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This will broadcast an emergency alert to all nearby devices.',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: AppTheme.spaceMd),
            TextField(
              controller: alertController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Enter alert message...',
                border: OutlineInputBorder(),
                labelText: 'Alert Message',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (alertController.text.trim().isNotEmpty) {
                _sendEmergencyAlert(alertController.text.trim());
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
            ),
            child: const Text('Send Alert'),
          ),
        ],
      ),
    );
  }

  void _sendEmergencyAlert(String message) {
    final userViewModel = context.read<UserViewModel>();
    final notificationViewModel = context.read<NotificationViewModel>();
    final roomViewModel = context.read<RoomViewModel>();
    
    // Create notification for the alert on this device
    notificationViewModel.createNotification(
      DateTime.now().millisecondsSinceEpoch.toString(),
      '🚨 Emergency Alert',
      message,
      NotificationType.alert,
    );
    
    // Broadcast alert to nearby devices
    if (roomViewModel.isRoomActive) {
      // Send through room if active
      roomViewModel.sendEmergencyAlert(message, userViewModel.user?.name ?? 'Someone');
    }
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emergency alert broadcasted to nearby devices'),
        backgroundColor: AppTheme.error,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showAllNotifications(NotificationViewModel notificationViewModel) {
    final roomViewModel = context.read<RoomViewModel>();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppTheme.radiusXl),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: AppTheme.spaceMd),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.mediumGray,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Title and Clear All button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceLg,
                  vertical: AppTheme.spaceSm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'All Notifications',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Row(
                      children: [
                        if (notificationViewModel.notifications.isNotEmpty)
                          TextButton(
                            onPressed: () async {
                              await notificationViewModel.deleteAllNotifications();
                              if (context.mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('All notifications cleared'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              }
                            },
                            child: const Text(
                              'Clear All',
                              style: TextStyle(
                                color: AppTheme.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Scrollable notifications
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(AppTheme.spaceLg),
                  children: [
                    // Resource offers (reversed for newest first)
                    ...roomViewModel.offeredResources.reversed.map(
                      (resource) => _buildResourceNotificationCard(
                        title: '📦 ${resource.item ?? "Resource"} Offered',
                        message: '${resource.deviceName} offers ${resource.quantity} ${resource.item ?? "resource"}(s)',
                        isOffer: true,
                      ),
                    ),
                    // Resource requests (reversed for newest first)
                    ...roomViewModel.requestedResources.reversed.map(
                      (resource) => _buildResourceNotificationCard(
                        title: '❓ ${resource.item ?? "Resource"} Requested',
                        message: '${resource.deviceName} needs ${resource.quantity} ${resource.item ?? "resource"}(s)',
                        isOffer: false,
                      ),
                    ),
                    // Regular notifications (reversed for newest first)
                    // Filter out any that might be resource-related to avoid duplicates
                    ...notificationViewModel.notifications.reversed
                        .where((n) => !n.title.contains('Resource Offered') && 
                                     !n.title.contains('Resource Requested'))
                        .map((notification) => _buildNotificationCard(notification)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUserNameDialog({required bool isJoining}) {
    final userViewModel = context.read<UserViewModel>();
    
    // Check if user profile is complete
    if (!userViewModel.isProfileComplete) {
      final missing = userViewModel.missingFields;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please complete your profile first.\nMissing: ${missing.join(", ")}',
          ),
          backgroundColor: AppTheme.error,
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Go to Profile',
            textColor: AppTheme.white,
            onPressed: () {
              // Navigate to profile page
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfilePage(),
                ),
              );
            },
          ),
        ),
      );
      return;
    }
    
    // Navigate directly to NetworkScreen with user's name and phone
    if (isJoining) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NetworkScreen(
            userName: userViewModel.user!.name,
            phoneNumber: userViewModel.user!.primaryPhone,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<NotificationViewModel, RoomViewModel>(
      builder: (context, notificationViewModel, roomViewModel, child) {
        final bool isInActiveRoom = roomViewModel.isRoomActive;
        
        return Scaffold(
          backgroundColor: AppTheme.white,
          body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(notificationViewModel),

            // Main Content - Split into fixed top and scrollable bottom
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

                    // Show active room card OR join/initiate cards (Fixed top section)
                    if (isInActiveRoom) ...[
                      // Show hosting area card (can open chat)
                      _buildActiveRoomCard(roomViewModel),
                      
                      const SizedBox(height: AppTheme.spaceMd),
                      
                      // Show disabled join card
                      _buildDisabledJoinCard(),
                    ] else ...[
                      // Join Card
                      _buildActionCard(
                        title: 'Join',
                        subtitle: 'join an existing emergency\ncommunication',
                        icon: Icons.group_add,
                        onTap: () {
                          _showUserNameDialog(isJoining: true);
                        },
                      ),

                      const SizedBox(height: AppTheme.spaceMd),

                      // Initiate Card
                      _buildActionCard(
                        title: 'Initiate',
                        subtitle: 'Start a new\ncommunication',
                        icon: Icons.add,
                        onTap: () {
                          final userViewModel = context.read<UserViewModel>();
                          
                          // Check if user profile is complete
                          if (!userViewModel.isProfileComplete) {
                            final missing = userViewModel.missingFields;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Please complete your profile first.\nMissing: ${missing.join(", ")}',
                                ),
                                backgroundColor: AppTheme.error,
                                duration: const Duration(seconds: 3),
                                action: SnackBarAction(
                                  label: 'Go to Profile',
                                  textColor: AppTheme.white,
                                  onPressed: () {
                                    // Navigate to profile page
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const ProfilePage(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                            return;
                          }
                          
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CreateRoomScreen(),
                            ),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: AppTheme.spaceSm),

                    // Scrollable notifications section (Bottom section)
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // Notifications Section (limited to 2) with constraints
                            // Only show if there are actual notifications or resources
                            if ((notificationViewModel.notifications.isNotEmpty && 
                                 notificationViewModel.notifications.any((n) => 
                                   !n.title.contains('Resource Offered') && 
                                   !n.title.contains('Resource Requested'))) ||
                                roomViewModel.offeredResources.isNotEmpty ||
                                roomViewModel.requestedResources.isNotEmpty)
                              SizedBox(
                                width: double.infinity,
                                child: _buildNotificationsList(notificationViewModel),
                              ),

                            const SizedBox(height: AppTheme.spaceMd),
                          ],
                        ),
                      ),
                    ),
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

          const Spacer(),

          // Alert signal icon (right side)
          InkWell(
            onTap: () => _showAlertDialog(),
            borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
            child: Container(
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: AppTheme.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning,
                color: AppTheme.white,
                size: AppTheme.iconMd,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveRoomCard(RoomViewModel roomViewModel) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const RoomChatScreen(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spaceXl),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryRed.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Existing Room',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  Text(
                    'Room: ${roomViewModel.roomName ?? 'Unknown'}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: AppTheme.spaceLg),

            // Icon container with active indicator
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppTheme.warning.withOpacity(0.4),
                    AppTheme.warning.withOpacity(0.2),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.warning,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.radar,
                    color: AppTheme.white,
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

  Widget _buildDisabledJoinCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceXl),
      decoration: BoxDecoration(
        color: AppTheme.veryLightGray,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Join',
                  style: AppTheme.pageTitle.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSm),
                const Text(
                  'Hosting Room\n(Cannot Join)',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: AppTheme.spaceLg),

          // Disabled icon container
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  AppTheme.primaryRed.withOpacity(0.15),
                  AppTheme.primaryRed.withOpacity(0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.lightGray,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.block,
                  color: AppTheme.white,
                  size: AppTheme.iconLg,
                ),
              ),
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

  Widget _buildNotificationsList(NotificationViewModel notificationViewModel) {
    final regularNotifications = notificationViewModel.notifications;
    final roomViewModel = context.read<RoomViewModel>();
    
    // Combine regular notifications with resource notifications (reversed for newest first)
    final List<Widget> notificationWidgets = [];
    
    // Add resource offers (reversed)
    for (final resource in roomViewModel.offeredResources.reversed) {
      notificationWidgets.add(
        _buildResourceNotificationCard(
          title: '📦 ${resource.item ?? "Resource"} Offered',
          message: '${resource.deviceName} offers ${resource.quantity} ${resource.item ?? "resource"}(s)',
          isOffer: true,
        ),
      );
    }
    
    // Add resource requests (reversed)
    for (final resource in roomViewModel.requestedResources.reversed) {
      notificationWidgets.add(
        _buildResourceNotificationCard(
          title: '❓ ${resource.item ?? "Resource"} Requested',
          message: '${resource.deviceName} needs ${resource.quantity} ${resource.item ?? "resource"}(s)',
          isOffer: false,
        ),
      );
    }
    
    // Add regular notifications (reversed) - exclude resource-related ones
    for (final notification in regularNotifications.reversed) {
      if (!notification.title.contains('Resource Offered') && 
          !notification.title.contains('Resource Requested')) {
        notificationWidgets.add(_buildNotificationCard(notification));
      }
    }
    
    // Calculate total for "Show More" button
    final totalNotifications = notificationWidgets.length;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Show only first 2 notifications
            ...notificationWidgets.take(2).map(
              (widget) => ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth,
                ),
                child: widget,
              ),
            ),
            
            // View All button if there are more than 2
            if (totalNotifications > 2)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth,
                ),
                child: Center(
                  child: TextButton.icon(
                    onPressed: () => _showAllNotifications(notificationViewModel),
                    icon: const Icon(Icons.list, color: AppTheme.primaryRed, size: 18),
                    label: Flexible(
                      child: Text(
                        'View All ($totalNotifications)',
                        style: const TextStyle(
                          color: AppTheme.primaryRed,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    return Container(
      width: double.infinity,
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

  Widget _buildResourceNotificationCard({
    required String title,
    required String message,
    required bool isOffer,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isOffer ? AppTheme.success : AppTheme.warning,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSm),
            decoration: BoxDecoration(
              color: (isOffer ? AppTheme.success : AppTheme.warning).withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(
              isOffer ? Icons.inventory_2 : Icons.help_outline,
              color: isOffer ? AppTheme.success : AppTheme.warning,
              size: AppTheme.iconMd,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMd),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppTheme.spaceXs),
                Text(
                  message,
                  style: AppTheme.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppTheme.spaceXs),
                const Text(
                  'Just now',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.mediumGray,
                  ),
                ),
              ],
            ),
          ),
        ],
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
