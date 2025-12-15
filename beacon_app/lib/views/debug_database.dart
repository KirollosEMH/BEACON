import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../database/viewmodels/user_viewmodel.dart';
import '../database/viewmodels/notification_viewmodel.dart';
import '../database/models/notification_model.dart';
import '../database/models/chat_history_model.dart';
import '../database/models/saved_resource_model.dart';
import '../database/models/emergency_alert_model.dart';
import '../database/models/room_history_model.dart';
import '../database/repositories/chat_history_repository.dart';
import '../database/repositories/saved_resource_repository.dart';
import '../database/repositories/emergency_alert_repository.dart';
import '../database/repositories/room_history_repository.dart';
import '../theme/app_theme.dart';

class DebugDatabaseScreen extends StatefulWidget {
  const DebugDatabaseScreen({super.key});

  @override
  State<DebugDatabaseScreen> createState() => _DebugDatabaseScreenState();
}

class _DebugDatabaseScreenState extends State<DebugDatabaseScreen> {
  // Repositories for new tables
  final ChatHistoryRepository _chatHistoryRepo = ChatHistoryRepository();
  final SavedResourceRepository _savedResourceRepo = SavedResourceRepository();
  final EmergencyAlertRepository _emergencyAlertRepo = EmergencyAlertRepository();
  final RoomHistoryRepository _roomHistoryRepo = RoomHistoryRepository();

  // Data lists
  List<ChatHistoryModel> _chatHistory = [];
  List<SavedResourceModel> _savedResources = [];
  List<EmergencyAlertModel> _emergencyAlerts = [];
  List<RoomHistoryModel> _roomHistory = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    
    try {
      // Load from ViewModels
      if (mounted) {
        context.read<UserViewModel>().loadUser();
        context.read<NotificationViewModel>().loadNotifications();
      }
      
      // Load from repositories
      _chatHistory = await _chatHistoryRepo.getAllMessages();
      _savedResources = await _savedResourceRepo.getAllResources();
      _emergencyAlerts = await _emergencyAlertRepo.getAllAlerts();
      _roomHistory = await _roomHistoryRepo.getAllRooms();
    } catch (e) {
      debugPrint("Error loading data: $e");
    }
    
    if (mounted) {
      setState(() => _isLoading = false);
    }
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
      final notificationVM = context.read<NotificationViewModel>();

      // Add test chat history
      await _chatHistoryRepo.saveMessage(ChatHistoryModel(
        roomId: 'test_room_001',
        roomName: 'Emergency Zone A',
        senderName: 'John Doe',
        senderPhone: '+1234567890',
        message: 'Hello everyone, checking in!',
        messageType: 'text',
        isOwnMessage: false,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ));
      
      await _chatHistoryRepo.saveMessage(ChatHistoryModel(
        roomId: 'test_room_001',
        roomName: 'Emergency Zone A',
        senderName: 'You',
        message: 'I am safe at the shelter.',
        messageType: 'text',
        isOwnMessage: true,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      ));

      // Add test saved resources
      await _savedResourceRepo.saveResource(SavedResourceModel(
        roomId: 'test_room_001',
        type: 'offer',
        category: 'Medical',
        item: 'First Aid Kit',
        quantity: 5,
        description: 'Complete emergency first aid kits',
        ownerName: 'Jane Smith',
        ownerPhone: '+0987654321',
        status: 'active',
        timestamp: DateTime.now(),
      ));
      
      await _savedResourceRepo.saveResource(SavedResourceModel(
        roomId: 'test_room_001',
        type: 'request',
        category: 'Food',
        item: 'Water Bottles',
        quantity: 20,
        description: 'Need clean drinking water',
        urgency: 'High',
        ownerName: 'Bob Wilson',
        status: 'active',
        timestamp: DateTime.now(),
      ));

      // Add test emergency alert
      await _emergencyAlertRepo.saveAlert(EmergencyAlertModel(
        alertType: 'sos',
        message: 'Person trapped in building B, need immediate help!',
        senderName: 'Emergency Responder',
        senderPhone: '+1122334455',
        roomId: 'test_room_001',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      ));

      // Add test room history
      await _roomHistoryRepo.saveRoomJoin(RoomHistoryModel(
        roomName: 'Emergency Zone A',
        hostName: 'City Emergency Services',
        joinedAt: DateTime.now().subtract(const Duration(days: 1)),
        leftAt: DateTime.now().subtract(const Duration(hours: 20)),
        participantCount: 15,
      ));

      // Add test notifications
      await notificationVM.createNotification(
        'test_notif_001',
        'Emergency Alert',
        'This is a test emergency notification',
        NotificationType.emergency,
      );
      await notificationVM.createNotification(
        'test_notif_002',
        'Resource Available',
        'New resource offer in your area',
        NotificationType.info,
      );

      await _loadAllData();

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

  Future<void> _clearAllData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text('This will delete all data from all tables. This action cannot be undone. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _chatHistoryRepo.deleteAllMessages();
        await _savedResourceRepo.deleteAllResources();
        await _emergencyAlertRepo.deleteAllAlerts();
        await _roomHistoryRepo.clearAllHistory();
        
        await _loadAllData();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('All data cleared')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error clearing data: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        title: const Text('Database Debug (v6)', style: TextStyle(color: AppTheme.black)),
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
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _clearAllData,
            tooltip: 'Clear All Data',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildUserSection(),
                const SizedBox(height: 16),
                _buildNotificationsSection(),
                const SizedBox(height: 16),
                _buildChatHistorySection(),
                const SizedBox(height: 16),
                _buildSavedResourcesSection(),
                const SizedBox(height: 16),
                _buildEmergencyAlertsSection(),
                const SizedBox(height: 16),
                _buildRoomHistorySection(),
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

  Widget _buildChatHistorySection() {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.chat_bubble, color: AppTheme.primaryRed),
        title: Text('Chat History (${_chatHistory.length})'),
        subtitle: const Text('Persisted room messages'),
        children: [
          if (_chatHistory.isEmpty)
            const ListTile(
              title: Text('No chat history'),
              subtitle: Text('Messages from rooms will be saved here'),
            )
          else
            ..._chatHistory.take(20).map((chat) {
              return ListTile(
                leading: Icon(
                  chat.isOwnMessage ? Icons.arrow_forward : Icons.arrow_back,
                  color: chat.isOwnMessage ? Colors.blue : Colors.green,
                ),
                title: Text(chat.senderName),
                subtitle: Text(
                  '${chat.message}\n'
                  'Room: ${chat.roomName}\n'
                  'Type: ${chat.messageType}\n'
                  'Time: ${_formatDateTime(chat.timestamp)}',
                ),
              );
            }),
          if (_chatHistory.length > 20)
            ListTile(
              title: Text('... and ${_chatHistory.length - 20} more'),
            ),
        ],
      ),
    );
  }

  Widget _buildSavedResourcesSection() {
    final offers = _savedResources.where((r) => r.type == 'offer').length;
    final requests = _savedResources.where((r) => r.type == 'request').length;

    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.inventory, color: AppTheme.primaryRed),
        title: Text('Saved Resources (${_savedResources.length})'),
        subtitle: Text('Offers: $offers | Requests: $requests'),
        children: [
          if (_savedResources.isEmpty)
            const ListTile(
              title: Text('No saved resources'),
              subtitle: Text('Resource offers/requests will be saved here'),
            )
          else
            ..._savedResources.map((resource) {
              return ListTile(
                leading: Icon(
                  resource.type == 'offer' ? Icons.volunteer_activism : Icons.help_outline,
                  color: resource.type == 'offer' ? Colors.green : Colors.orange,
                ),
                title: Text('${resource.category}: ${resource.item}'),
                subtitle: Text(
                  'Type: ${resource.type.toUpperCase()}\n'
                  'Quantity: ${resource.quantity}\n'
                  'Owner: ${resource.ownerName}\n'
                  'Status: ${resource.status}\n'
                  '${resource.urgency != null ? "Urgency: ${resource.urgency}\n" : ""}'
                  'Time: ${_formatDateTime(resource.timestamp)}',
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildEmergencyAlertsSection() {
    final unacknowledged = _emergencyAlerts.where((a) => !a.acknowledged).length;

    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.warning, color: Colors.red),
        title: Text('Emergency Alerts (${_emergencyAlerts.length})'),
        subtitle: Text('Unacknowledged: $unacknowledged'),
        children: [
          if (_emergencyAlerts.isEmpty)
            const ListTile(
              title: Text('No emergency alerts'),
              subtitle: Text('SOS alerts will be saved here'),
            )
          else
            ..._emergencyAlerts.map((alert) {
              return ListTile(
                leading: Icon(
                  Icons.sos,
                  color: alert.acknowledged ? Colors.grey : Colors.red,
                ),
                title: Text('${alert.alertType.toUpperCase()} from ${alert.senderName}'),
                subtitle: Text(
                  '${alert.message}\n'
                  'Phone: ${alert.senderPhone ?? "N/A"}\n'
                  'Room: ${alert.roomId ?? "N/A"}\n'
                  'Acknowledged: ${alert.acknowledged ? "Yes" : "No"}\n'
                  'Time: ${_formatDateTime(alert.timestamp)}',
                ),
                trailing: !alert.acknowledged && alert.id != null
                    ? IconButton(
                        icon: const Icon(Icons.check_circle, color: Colors.green),
                        onPressed: () async {
                          await _emergencyAlertRepo.acknowledgeAlert(alert.id!);
                          await _loadAllData();
                        },
                        tooltip: 'Acknowledge',
                      )
                    : null,
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRoomHistorySection() {
    final favorites = _roomHistory.where((r) => r.isFavorite).length;

    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.meeting_room, color: AppTheme.primaryRed),
        title: Text('Room History (${_roomHistory.length})'),
        subtitle: Text('Favorites: $favorites'),
        children: [
          if (_roomHistory.isEmpty)
            const ListTile(
              title: Text('No room history'),
              subtitle: Text('Joined rooms will be saved here'),
            )
          else
            ..._roomHistory.map((room) {
              return ListTile(
                leading: Icon(
                  room.isFavorite ? Icons.star : Icons.meeting_room,
                  color: room.isFavorite ? Colors.amber : Colors.grey,
                ),
                title: Text(room.roomName),
                subtitle: Text(
                  'Host: ${room.hostName ?? "Unknown"}\n'
                  'Joined: ${_formatDateTime(room.joinedAt)}\n'
                  'Left: ${room.leftAt != null ? _formatDateTime(room.leftAt!) : "Still active"}\n'
                  'Participants: ${room.participantCount ?? "Unknown"}',
                ),
                trailing: room.id != null
                    ? IconButton(
                        icon: Icon(
                          room.isFavorite ? Icons.star : Icons.star_border,
                          color: room.isFavorite ? Colors.amber : Colors.grey,
                        ),
                        onPressed: () async {
                          await _roomHistoryRepo.toggleFavorite(room.id!, !room.isFavorite);
                          await _loadAllData();
                        },
                        tooltip: room.isFavorite ? 'Remove from favorites' : 'Add to favorites',
                      )
                    : null,
              );
            }),
        ],
      ),
    );
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dt = DateTime.parse(timestamp);
      return _formatDateTime(dt);
    } catch (e) {
      return timestamp;
    }
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
