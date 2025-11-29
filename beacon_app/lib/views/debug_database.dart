import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../database/viewmodels/user_viewmodel.dart';
import '../database/viewmodels/device_viewmodel.dart';
import '../database/viewmodels/message_viewmodel.dart';
import '../database/viewmodels/resource_viewmodel.dart';
import '../database/viewmodels/alert_viewmodel.dart';
import '../database/viewmodels/activity_log_viewmodel.dart';
import '../database/viewmodels/notification_viewmodel.dart';
import '../database/models/device_model.dart';
import '../database/models/notification_model.dart';
import '../theme/app_theme.dart';

class DebugDatabaseScreen extends StatefulWidget {
  const DebugDatabaseScreen({super.key});

  @override
  State<DebugDatabaseScreen> createState() => _DebugDatabaseScreenState();
}

class _DebugDatabaseScreenState extends State<DebugDatabaseScreen> {
  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  void _loadAllData() {
    context.read<UserViewModel>().loadUser();
    context.read<DeviceViewModel>().loadDevices();
    context.read<MessageViewModel>().loadMessages();
    context.read<ResourceViewModel>().loadResources();
    context.read<AlertViewModel>().loadAlerts();
    context.read<ActivityLogViewModel>().loadLogs();
    context.read<NotificationViewModel>().loadNotifications();
  }

  void _showAddTestDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Test Data'),
        content: const Text('This will add sample data to all tables. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _generateTestData();
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }

  Future<void> _generateTestData() async {
    try {
      final deviceVM = context.read<DeviceViewModel>();
      final messageVM = context.read<MessageViewModel>();
      final resourceVM = context.read<ResourceViewModel>();
      final alertVM = context.read<AlertViewModel>();
      final activityVM = context.read<ActivityLogViewModel>();

      await deviceVM.saveDevice(
        DeviceModel(
          deviceId: 'test_device_001',
          deviceName: 'Test Phone 1',
          lastSeen: DateTime.now().toIso8601String(),
          signalStrength: -45,
          status: 'online',
        ),
      );

      await deviceVM.saveDevice(
        DeviceModel(
          deviceId: 'test_device_002',
          deviceName: 'Test Tablet',
          lastSeen: DateTime.now().toIso8601String(),
          signalStrength: -60,
          status: 'online',
        ),
      );

      await messageVM.sendTextMessage('test_device_001', 'test_device_002', 'Hello from device 1');
      await messageVM.sendBroadcast('test_device_001', 'Broadcast message to all');

      await resourceVM.requestResource(
        userId: 1,
        type: 'food',
        itemName: 'Water',
        quantity: '10 bottles',
      );
      await resourceVM.offerResource(
        userId: 1,
        type: 'medical',
        itemName: 'First Aid Kit',
        quantity: '2 kits',
      );

      await alertVM.createCriticalAlert(
        alertType: 'earthquake',
        message: 'Magnitude 5.2 detected',
        senderDeviceId: 'test_device_001',
      );

      await activityVM.logUserAction('test_data_generation', 'Generated test data successfully');

      final notificationVM = context.read<NotificationViewModel>();
      await notificationVM.createNotification(
        'notif_001',
        'Emergency Alert',
        'This is a test emergency notification',
        NotificationType.emergency,
      );
      await notificationVM.createNotification(
        'notif_002',
        'Device Connected',
        'New device connected to the network',
        NotificationType.device,
      );
      await notificationVM.createNotification(
        'notif_003',
        'System Info',
        'System check completed successfully',
        NotificationType.info,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Test data generated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating test data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        title: const Text('Database Debug', style: TextStyle(color: AppTheme.black)),
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllData,
            tooltip: 'Refresh All',
          ),
          IconButton(
            icon: const Icon(Icons.science),
            onPressed: _showAddTestDataDialog,
            tooltip: 'Generate Test Data',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildUserSection(),
          const SizedBox(height: 16),
          _buildDevicesSection(),
          const SizedBox(height: 16),
          _buildMessagesSection(),
          const SizedBox(height: 16),
          _buildResourcesSection(),
          const SizedBox(height: 16),
          _buildAlertsSection(),
          const SizedBox(height: 16),
          _buildActivityLogsSection(),
          const SizedBox(height: 16),
          _buildNotificationsSection(),
        ],
      ),
    );
  }

  Widget _buildUserSection() {
    return Consumer<UserViewModel>(
      builder: (context, viewModel, child) {
        final userCount = viewModel.user != null ? 1 : 0;
        final contactCount = viewModel.emergencyContacts.length;

        return Card(
          child: ExpansionTile(
            leading: const Icon(Icons.person, color: AppTheme.primaryRed),
            title: Text('Users ($userCount) + Contacts ($contactCount)'),
            children: [
              if (viewModel.user != null)
                ListTile(
                  title: Text('Name: ${viewModel.user!.name}'),
                  subtitle: Text(
                    'Blood Type: ${viewModel.user!.bloodType}\n'
                    'Phone: ${viewModel.user!.primaryPhone}\n'
                    'ID: ${viewModel.user!.id}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                        text: 'ID: ${viewModel.user!.id}\n'
                            'Name: ${viewModel.user!.name}\n'
                            'Blood: ${viewModel.user!.bloodType}\n'
                            'Phone: ${viewModel.user!.primaryPhone}',
                      ));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('User data copied')),
                      );
                    },
                  ),
                ),
              if (viewModel.emergencyContacts.isNotEmpty)
                ...viewModel.emergencyContacts.map((contact) {
                  return ListTile(
                    leading: const Icon(Icons.contacts, size: 20),
                    title: Text(contact.name),
                    subtitle: Text(
                      'Phone: ${contact.phone}\n'
                      'Order: ${contact.displayOrder}\n'
                      'ID: ${contact.id}',
                    ),
                  );
                }),
              if (viewModel.user == null)
                const ListTile(
                  title: Text('No user data'),
                  subtitle: Text('Create a user from the Profile page'),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDevicesSection() {
    return Consumer<DeviceViewModel>(
      builder: (context, viewModel, child) {
        return Card(
          child: ExpansionTile(
            leading: const Icon(Icons.devices, color: AppTheme.primaryRed),
            title: Text('Devices (${viewModel.devices.length})'),
            subtitle: Text('Online: ${viewModel.onlineDevices.length}'),
            children: [
              if (viewModel.devices.isEmpty)
                const ListTile(
                  title: Text('No devices found'),
                  subtitle: Text('Use test data generator to add devices'),
                )
              else
                ...viewModel.devices.map((device) {
                  return ListTile(
                    leading: Icon(
                      device.status == 'online' ? Icons.wifi : Icons.wifi_off,
                      color: device.status == 'online' ? Colors.green : Colors.grey,
                    ),
                    title: Text(device.deviceName),
                    subtitle: Text(
                      'ID: ${device.deviceId}\n'
                      'Status: ${device.status}\n'
                      'Signal: ${device.signalStrength} dBm\n'
                      'Last Seen: ${_formatTimestamp(device.lastSeen)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, size: 18),
                      onPressed: () => viewModel.removeDevice(device.deviceId),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessagesSection() {
    return Consumer<MessageViewModel>(
      builder: (context, viewModel, child) {
        return Card(
          child: ExpansionTile(
            leading: const Icon(Icons.message, color: AppTheme.primaryRed),
            title: Text('Messages (${viewModel.messages.length})'),
            subtitle: Text('Undelivered: ${viewModel.undeliveredCount}'),
            children: [
              if (viewModel.messages.isEmpty)
                const ListTile(
                  title: Text('No messages'),
                  subtitle: Text('Use test data generator to add messages'),
                )
              else
                ...viewModel.messages.take(10).map((message) {
                  return ListTile(
                    leading: Icon(
                      message.isBroadcast ? Icons.campaign : Icons.chat,
                      color: message.isDelivered ? Colors.green : Colors.orange,
                    ),
                    title: Text(
                      message.message.length > 50
                          ? '${message.message.substring(0, 50)}...'
                          : message.message,
                    ),
                    subtitle: Text(
                      'From: ${message.senderDeviceId}\n'
                      'To: ${message.receiverDeviceId ?? "Broadcast"}\n'
                      'Type: ${message.messageType} | '
                      'Status: ${message.isDelivered ? "Delivered" : "Pending"}\n'
                      'Time: ${_formatTimestamp(message.timestamp)}',
                    ),
                    trailing: message.id != null
                        ? IconButton(
                            icon: const Icon(Icons.delete, size: 18),
                            onPressed: () => viewModel.deleteMessage(message.id!),
                          )
                        : null,
                  );
                }),
              if (viewModel.messages.length > 10)
                ListTile(
                  title: Text('... and ${viewModel.messages.length - 10} more'),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResourcesSection() {
    return Consumer<ResourceViewModel>(
      builder: (context, viewModel, child) {
        return Card(
          child: ExpansionTile(
            leading: const Icon(Icons.inventory, color: AppTheme.primaryRed),
            title: Text('Resources (${viewModel.resources.length})'),
            subtitle: Text(
              'Requested: ${viewModel.requestedResources.length} | '
              'Offered: ${viewModel.offeredResources.length}',
            ),
            children: [
              if (viewModel.resources.isEmpty)
                const ListTile(
                  title: Text('No resources'),
                  subtitle: Text('Use test data generator to add resources'),
                )
              else
                ...viewModel.resources.map((resource) {
                  return ListTile(
                    leading: Icon(
                      resource.isRequested ? Icons.help_outline : Icons.volunteer_activism,
                      color: resource.isFulfilled ? Colors.green : AppTheme.primaryRed,
                    ),
                    title: Text(resource.type),
                    subtitle: Text(
                      'Quantity: ${resource.quantity}\n'
                      'Status: ${resource.status}\n'
                      'User ID: ${resource.userId ?? "N/A"}\n'
                      'Time: ${_formatTimestamp(resource.timestamp)}',
                    ),
                    trailing: resource.id != null
                        ? IconButton(
                            icon: const Icon(Icons.delete, size: 18),
                            onPressed: () => viewModel.deleteResource(resource.id!),
                          )
                        : null,
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertsSection() {
    return Consumer<AlertViewModel>(
      builder: (context, viewModel, child) {
        return Card(
          child: ExpansionTile(
            leading: const Icon(Icons.warning, color: AppTheme.primaryRed),
            title: Text('Alerts (${viewModel.alerts.length})'),
            subtitle: Text('Critical: ${viewModel.criticalAlertCount}'),
            children: [
              if (viewModel.alerts.isEmpty)
                const ListTile(
                  title: Text('No alerts'),
                  subtitle: Text('Use test data generator to add alerts'),
                )
              else
                ...viewModel.alerts.map((alert) {
                  return ListTile(
                    leading: Icon(
                      Icons.priority_high,
                      color: alert.isCritical
                          ? Colors.red
                          : alert.isHighPriority
                              ? Colors.orange
                              : Colors.blue,
                    ),
                    title: Text(alert.alertType.toUpperCase()),
                    subtitle: Text(
                      'Message: ${alert.message}\n'
                      'Priority: ${alert.priority}\n'
                      'From: ${alert.senderDeviceId}\n'
                      'Time: ${_formatTimestamp(alert.timestamp)}',
                    ),
                    trailing: alert.id != null
                        ? IconButton(
                            icon: const Icon(Icons.delete, size: 18),
                            onPressed: () => viewModel.deleteAlert(alert.id!),
                          )
                        : null,
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActivityLogsSection() {
    return Consumer<ActivityLogViewModel>(
      builder: (context, viewModel, child) {
        return Card(
          child: ExpansionTile(
            leading: const Icon(Icons.history, color: AppTheme.primaryRed),
            title: Text('Activity Logs (${viewModel.logs.length})'),
            children: [
              if (viewModel.logs.isEmpty)
                const ListTile(
                  title: Text('No activity logs'),
                  subtitle: Text('Activity will be logged automatically'),
                )
              else
                ...viewModel.logs.take(15).map((log) {
                  return ListTile(
                    leading: Icon(
                      _getEventIcon(log.eventType),
                      size: 20,
                      color: _getEventColor(log.eventType),
                    ),
                    title: Text(log.eventType),
                    subtitle: Text(
                      '${log.description}\n'
                      'Time: ${_formatTimestamp(log.timestamp)}',
                    ),
                  );
                }),
              if (viewModel.logs.length > 15)
                ListTile(
                  title: Text('... and ${viewModel.logs.length - 15} more'),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationsSection() {
    return Consumer<NotificationViewModel>(
      builder: (context, viewModel, child) {
        return Card(
          child: ExpansionTile(
            leading: const Icon(Icons.notifications, color: AppTheme.primaryRed),
            title: Text('Notifications (${viewModel.notifications.length})'),
            subtitle: Text('Unread: ${viewModel.unreadCount}'),
            children: [
              if (viewModel.notifications.isEmpty)
                const ListTile(
                  title: Text('No notifications'),
                  subtitle: Text('Notifications will appear here'),
                )
              else
                ...viewModel.notifications.map((notification) {
                  return ListTile(
                    leading: Icon(
                      notification.notificationType.icon,
                      color: notification.notificationType.color,
                    ),
                    title: Text(notification.title),
                    subtitle: Text(
                      '${notification.message}\n'
                      'Type: ${notification.type}\n'
                      'Read: ${notification.isRead == 1 ? "Yes" : "No"}\n'
                      'Time: ${_formatTimestamp(notification.timestamp)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (notification.isRead == 0)
                          IconButton(
                            icon: const Icon(Icons.mark_email_read, size: 20),
                            onPressed: () => viewModel.markAsRead(notification.id),
                            tooltip: 'Mark as read',
                          ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20),
                          onPressed: () => viewModel.deleteNotification(notification.id),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dt = DateTime.parse(timestamp);
      final now = DateTime.now();
      final diff = now.difference(dt);

      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inHours < 1) return '${diff.inMinutes}m ago';
      if (diff.inDays < 1) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (e) {
      return timestamp;
    }
  }

  IconData _getEventIcon(String eventType) {
    switch (eventType.toLowerCase()) {
      case 'user_action':
        return Icons.touch_app;
      case 'system_event':
        return Icons.settings;
      case 'error':
        return Icons.error;
      case 'network':
        return Icons.wifi;
      case 'message':
        return Icons.message;
      default:
        return Icons.event;
    }
  }

  Color _getEventColor(String eventType) {
    switch (eventType.toLowerCase()) {
      case 'error':
        return Colors.red;
      case 'network':
        return Colors.blue;
      case 'message':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
