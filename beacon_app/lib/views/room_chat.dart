import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nearby_connections/nearby_connections.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';

class RoomChatScreen extends StatefulWidget {
  const RoomChatScreen({super.key});

  @override
  State<RoomChatScreen> createState() => _RoomChatScreenState();
}

class _RoomChatScreenState extends State<RoomChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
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
                  child: Row(
                    children: [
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
                      const SizedBox(width: AppTheme.spaceMd),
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
    final isSystem = message.senderId == 'system';
    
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
                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      color: message.isSent
                          ? AppTheme.white.withOpacity(0.7)
                          : AppTheme.textSecondary,
                      fontSize: 11,
                    ),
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
