import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:image_picker/image_picker.dart';
import 'package:location/location.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';
import '../widgets/voice_message_bubble.dart';
import '../widgets/image_message_bubble.dart';
import '../widgets/location_message_bubble.dart';
import '../services/voice_message_service.dart';

class RoomChatScreen extends StatefulWidget {
  const RoomChatScreen({super.key});

  @override
  State<RoomChatScreen> createState() => _RoomChatScreenState();
}

class _RoomChatScreenState extends State<RoomChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final VoiceMessageService _voiceService = VoiceMessageService();
  final ImagePicker _imagePicker = ImagePicker();
  final Location _location = Location();
  bool _isRecording = false;
  bool _isSendingLocation = false;

  @override
  void initState() {
    super.initState();
    _voiceService.initialize();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendCurrentLocation() async {
    if (_isSendingLocation) return;
    
    setState(() => _isSendingLocation = true);
    
    try {
      debugPrint('[Location] Starting location request...');
      
      // Check if location service is enabled
      bool serviceEnabled = await _location.serviceEnabled();
      debugPrint('[Location] Service enabled: $serviceEnabled');
      
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        debugPrint('[Location] Service request result: $serviceEnabled');
        if (!serviceEnabled) {
          _showLocationError('Location services are disabled');
          return;
        }
      }
      
      // Check permission
      PermissionStatus permission = await _location.hasPermission();
      debugPrint('[Location] Current permission: $permission');
      
      if (permission == PermissionStatus.denied) {
        debugPrint('[Location] Requesting permission...');
        permission = await _location.requestPermission();
        debugPrint('[Location] Permission result: $permission');
        if (permission != PermissionStatus.granted && permission != PermissionStatus.grantedLimited) {
          _showLocationError('Location permission denied');
          return;
        }
      }
      
      if (permission == PermissionStatus.deniedForever) {
        _showLocationError('Location permission permanently denied. Please enable in settings.');
        return;
      }
      
      // Configure for balanced accuracy (faster than high accuracy on new devices)
      debugPrint('[Location] Configuring location settings...');
      await _location.changeSettings(
        accuracy: LocationAccuracy.balanced,
        interval: 1000,
        distanceFilter: 0,
      );
      
      // Try to get last known location first (much faster)
      LocationData? locationData;
      
      try {
        debugPrint('[Location] Trying to get current location...');
        locationData = await _location.getLocation().timeout(
          const Duration(seconds: 30),  // Increased timeout for new devices
          onTimeout: () {
            debugPrint('[Location] Timeout waiting for location');
            throw Exception('Location timeout');
          },
        );
        debugPrint('[Location] Got location: ${locationData.latitude}, ${locationData.longitude}');
      } catch (e) {
        debugPrint('[Location] Error getting location: $e');
        rethrow;
      }
      
      if (locationData.latitude == null || locationData.longitude == null) {
        _showLocationError('Could not get location');
        return;
      }
      
      // Send location message
      final roomViewModel = context.read<RoomViewModel>();
      
      try {
        await roomViewModel.sendLocationMessage(
          locationData.latitude!,
          locationData.longitude!,
          locationData.accuracy ?? 0,
        );
        
        // Scroll to bottom after sending
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Location shared (±${locationData.accuracy?.toStringAsFixed(0) ?? '?'}m accuracy)'),
              backgroundColor: AppTheme.success,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        debugPrint('[RoomChat] Failed to send location message: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Location received but failed to send: ${e.toString()}'),
              backgroundColor: AppTheme.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('[RoomChat] Error getting location: $e');
      _showLocationError('Failed to get location');
    } finally {
      if (mounted) {
        setState(() => _isSendingLocation = false);
      }
    }
  }

  void _showLocationError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppTheme.error,
        ),
      );
      setState(() => _isSendingLocation = false);
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final roomViewModel = context.read<RoomViewModel>();
    await roomViewModel.sendMessage(_messageController.text.trim());
    _messageController.clear();

    // Scroll to bottom after sending message
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Future<void> _pickAndSendImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 70, // Compress image to reduce size
        maxWidth: 1024,
        maxHeight: 1024,
      );
      
      if (pickedFile != null) {
        final roomViewModel = context.read<RoomViewModel>();
        await roomViewModel.sendImageMessage(pickedFile.path);
        
        // Scroll to bottom after sending
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (e) {
      debugPrint('[RoomChat] Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to pick image'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        decoration: const BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.lightGray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            const Text(
              'Send Image',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndSendImage(ImageSource.camera);
                  },
                ),
                _buildImageOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndSendImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceLg),
          ],
        ),
      ),
    );
  }

  Widget _buildImageOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppTheme.primaryRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppTheme.primaryRed, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _leaveRoom() async {
    final roomViewModel = context.read<RoomViewModel>();
    
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(roomViewModel.isHost ? 'Close Room?' : 'Leave Room?'),
        content: Text(
          roomViewModel.isHost
              ? 'This will close the room for all participants.'
              : 'Are you sure you want to leave this room?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryRed,
            ),
            child: Text(roomViewModel.isHost ? 'Close' : 'Leave'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (roomViewModel.isHost) {
        await roomViewModel.closeRoom();
      } else {
        await roomViewModel.leaveRoom();
      }

      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _showParticipants() {
    final roomViewModel = context.read<RoomViewModel>();
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer<RoomViewModel>(
          builder: (context, viewModel, child) {
            final participants = viewModel.connectedDevices;
            
            return Container(
              padding: const EdgeInsets.all(AppTheme.spaceXl),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Participants',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceMd,
                            vertical: AppTheme.spaceXs,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryRed,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${viewModel.connectedDevicesCount}',
                            style: const TextStyle(
                              color: AppTheme.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spaceLg),
                    
                    // Host
                    _buildParticipantTile(
                      viewModel.currentUserName ?? 'Host',
                      isHost: true,
                    ),

                    // Other participants
                    ...participants.map((device) {
                      return _buildParticipantTile(device.name);
                    }).toList(),

                    // Handle pending connections if host
                    if (viewModel.isHost && viewModel.pendingConnections.isNotEmpty) ...[
                      const SizedBox(height: AppTheme.spaceLg),
                      const Text(
                        'Pending Requests',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),
                      ...viewModel.pendingConnections.entries.map((entry) {
                        return _buildPendingRequestTile(
                          entry.key,
                          entry.value,
                          viewModel,
                        );
                      }).toList(),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildParticipantTile(String name, {bool isHost = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: isHost ? AppTheme.primaryRed.withOpacity(0.1) : AppTheme.veryLightGray,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isHost ? AppTheme.primaryRed : AppTheme.mediumGray,
            child: Icon(
              isHost ? Icons.star : Icons.person,
              color: AppTheme.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (isHost)
                  const Text(
                    'Room Host',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryRed,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingRequestTile(
    String endpointId,
    ConnectionInfo info,
    RoomViewModel viewModel,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: AppTheme.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppTheme.warning,
            child: Icon(
              Icons.person_add,
              color: AppTheme.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMd),
          Expanded(
            child: Text(
              info.endpointName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.check, color: AppTheme.success),
                onPressed: () {
                  viewModel.acceptConnection(endpointId, info);
                },
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppTheme.error),
                onPressed: () {
                  viewModel.rejectConnection(endpointId);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RoomViewModel>(
      builder: (context, roomViewModel, child) {
        // Auto-scroll when new messages arrive
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollToBottom();
          }
        });

        return Scaffold(
            backgroundColor: AppTheme.white,
            appBar: AppBar(
              backgroundColor: AppTheme.primaryRed,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppTheme.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomViewModel.roomName ?? 'Room',
                    style: const TextStyle(
                      color: AppTheme.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (roomViewModel.isHost)
                    Text(
                      '${roomViewModel.connectedDevicesCount} participants',
                      style: const TextStyle(
                        color: AppTheme.white,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
              actions: [
                if (roomViewModel.isHost)
                  // Participants button (host only)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.people, color: AppTheme.white),
                        onPressed: _showParticipants,
                      ),
                      if (roomViewModel.pendingConnections.isNotEmpty)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppTheme.warning,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${roomViewModel.pendingConnections.length}',
                              style: const TextStyle(
                                color: AppTheme.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                // Close/Leave room button
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: AppTheme.white),
                  onSelected: (value) {
                    if (value == 'leave') {
                      _leaveRoom();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'leave',
                      child: Row(
                        children: [
                          Icon(
                            roomViewModel.isHost ? Icons.close : Icons.exit_to_app,
                            color: AppTheme.primaryRed,
                          ),
                          const SizedBox(width: AppTheme.spaceMd),
                          Text(roomViewModel.isHost ? 'Close Room' : 'Leave Room'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            body: Column(
              children: [
                // Room closed banner
                if (roomViewModel.isRoomClosed)
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spaceMd),
                    color: AppTheme.error.withOpacity(0.1),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppTheme.error),
                        const SizedBox(width: AppTheme.spaceMd),
                        const Expanded(
                          child: Text(
                            'This room has been closed',
                            style: TextStyle(
                              color: AppTheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Messages list
                Expanded(
                  child: roomViewModel.messages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: AppTheme.mediumGray,
                              ),
                              const SizedBox(height: AppTheme.spaceLg),
                              Text(
                                'No messages yet',
                                style: AppTheme.subtitle,
                              ),
                              const SizedBox(height: AppTheme.spaceSm),
                              Text(
                                'Start the conversation!',
                                style: AppTheme.caption,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(AppTheme.spaceLg),
                          itemCount: roomViewModel.messages.length,
                          itemBuilder: (context, index) {
                            final message = roomViewModel.messages[index];
                            return _buildMessageBubble(message);
                          },
                        ),
                ),

                // Message input
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: _isRecording
                      ? VoiceRecorderWidget(
                          onRecordingComplete: (path, duration) async {
                            setState(() => _isRecording = false);
                            final roomVM = context.read<RoomViewModel>();
                            await roomVM.sendVoiceMessage(path, duration);
                            WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                          },
                          onCancel: () {
                            setState(() => _isRecording = false);
                          },
                        )
                      : Row(
                          children: [
                            // Voice message button
                            Container(
                              decoration: BoxDecoration(
                                color: roomViewModel.isRoomClosed
                                    ? AppTheme.mediumGray.withOpacity(0.5)
                                    : AppTheme.primaryRed.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.mic,
                                  color: roomViewModel.isRoomClosed
                                      ? AppTheme.mediumGray
                                      : AppTheme.primaryRed,
                                ),
                                onPressed: roomViewModel.isRoomClosed
                                    ? null
                                    : () => setState(() => _isRecording = true),
                                tooltip: 'Send voice message',
                              ),
                            ),
                            // Image message button
                            Container(
                              decoration: BoxDecoration(
                                color: roomViewModel.isRoomClosed
                                    ? AppTheme.mediumGray.withOpacity(0.5)
                                    : AppTheme.primaryRed.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.image,
                                  color: roomViewModel.isRoomClosed
                                      ? AppTheme.mediumGray
                                      : AppTheme.primaryRed,
                                ),
                                onPressed: roomViewModel.isRoomClosed
                                    ? null
                                    : _showImagePickerOptions,
                                tooltip: 'Send image',
                              ),
                            ),
                            // Location message button
                            Container(
                              decoration: BoxDecoration(
                                color: roomViewModel.isRoomClosed
                                    ? AppTheme.mediumGray.withOpacity(0.5)
                                    : AppTheme.primaryRed.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: _isSendingLocation
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation(AppTheme.primaryRed),
                                        ),
                                      )
                                    : Icon(
                                        Icons.location_on,
                                        color: roomViewModel.isRoomClosed
                                            ? AppTheme.mediumGray
                                            : AppTheme.primaryRed,
                                      ),
                                onPressed: roomViewModel.isRoomClosed || _isSendingLocation
                                    ? null
                                    : _sendCurrentLocation,
                                tooltip: 'Share location',
                              ),
                            ),
                            const SizedBox(width: AppTheme.spaceSm),
                            Expanded(
                              child: TextField(
                                controller: _messageController,
                                enabled: !roomViewModel.isRoomClosed,
                                decoration: InputDecoration(
                                  hintText: roomViewModel.isRoomClosed
                                      ? 'Room closed'
                                      : 'Type a message...',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(25),
                                    borderSide: const BorderSide(color: AppTheme.lightGray),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(25),
                                    borderSide: const BorderSide(color: AppTheme.lightGray),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(25),
                                    borderSide: const BorderSide(color: AppTheme.primaryRed),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppTheme.spaceLg,
                                    vertical: AppTheme.spaceMd,
                                  ),
                                  filled: true,
                                  fillColor: roomViewModel.isRoomClosed
                                      ? AppTheme.veryLightGray
                                      : AppTheme.white,
                                ),
                                maxLines: null,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) => _sendMessage(),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spaceSm),
                            Container(
                              decoration: BoxDecoration(
                                color: roomViewModel.isRoomClosed
                                    ? AppTheme.mediumGray
                                    : AppTheme.primaryRed,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.send, color: AppTheme.white),
                                onPressed: roomViewModel.isRoomClosed ? null : _sendMessage,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          );
      }
        );
  // }
      }
    // );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isSystem = message.senderId == 'system' || message.isSystemMessage;
    
    if (isSystem) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: AppTheme.spaceSm),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceMd,
            vertical: AppTheme.spaceXs,
          ),
          decoration: BoxDecoration(
            color: AppTheme.mediumGray.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            message.message,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // Check if it's a voice message
    if (message.isVoiceMessage) {
      return Align(
        alignment: message.isSent ? Alignment.centerRight : Alignment.centerLeft,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.75,
                minWidth: 200,
              ),
              child: Column(
                crossAxisAlignment:
                    message.isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!message.isSent)
                    Padding(
                      padding: const EdgeInsets.only(left: AppTheme.spaceSm, bottom: 4),
                      child: Text(
                        message.senderName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  VoiceMessageBubble(message: message),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, right: 4),
                    child: Text(
                      _formatTime(message.timestamp),
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    // Check if it's an image message
    if (message.isImageMessage) {
      return Align(
        alignment: message.isSent ? Alignment.centerRight : Alignment.centerLeft,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.75,
              ),
              child: Column(
                crossAxisAlignment:
                    message.isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!message.isSent)
                    Padding(
                      padding: const EdgeInsets.only(left: AppTheme.spaceSm, bottom: 4),
                      child: Text(
                        message.senderName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ImageMessageBubble(message: message),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, right: 4),
                    child: Text(
                      _formatTime(message.timestamp),
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    // Check if it's a location message
    if (message.isLocationMessage) {
      return Align(
        alignment: message.isSent ? Alignment.centerRight : Alignment.centerLeft,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.75,
              ),
              child: Column(
                crossAxisAlignment:
                    message.isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!message.isSent)
                    Padding(
                      padding: const EdgeInsets.only(left: AppTheme.spaceSm, bottom: 4),
                      child: Text(
                        message.senderName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  LocationMessageBubble(message: message),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, right: 4),
                    child: Text(
                      _formatTime(message.timestamp),
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    return Align(
      alignment: message.isSent ? Alignment.centerRight : Alignment.centerLeft,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth * 0.75,
            ),
        child: Column(
          crossAxisAlignment:
              message.isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!message.isSent)
              Padding(
                padding: const EdgeInsets.only(left: AppTheme.spaceSm, bottom: 4),
                child: Text(
                  message.senderName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceLg,
                vertical: AppTheme.spaceMd,
              ),
              decoration: BoxDecoration(
                color: message.isSent
                    ? AppTheme.primaryRed
                    : AppTheme.veryLightGray,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(message.isSent ? 20 : 4),
                  bottomRight: Radius.circular(message.isSent ? 4 : 20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.message,
                    style: TextStyle(
                      color: message.isSent ? AppTheme.white : AppTheme.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(message.timestamp),
                        style: TextStyle(
                          color: message.isSent
                              ? AppTheme.white.withOpacity(0.7)
                              : AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Text-to-Speech button
                      TextToSpeechButton(
                        text: message.message,
                        messageId: message.id,
                        iconColor: message.isSent ? AppTheme.white : AppTheme.primaryRed,
                        backgroundColor: message.isSent 
                            ? AppTheme.white.withOpacity(0.2) 
                            : AppTheme.primaryRed.withOpacity(0.1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
