import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/viewmodels/group_chat_viewmodel.dart';
import '../models/chat_room.dart';
import '../models/group_message.dart';
import '../services/device_id_service.dart';

class RoomListView extends StatefulWidget {
  const RoomListView({super.key});

  @override
  State<RoomListView> createState() => _RoomListViewState();
}

class _RoomListViewState extends State<RoomListView> {
  double _distanceFilter = 100; // placeholder slider value
  final _roomNameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupChatViewModel>();
    
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Rooms')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Distance Filter (placeholder)'),
                Slider(
                  value: _distanceFilter,
                  min: 10,
                  max: 300,
                  divisions: 29,
                  label: '${_distanceFilter.round()} m',
                  onChanged: (v) => setState(() => _distanceFilter = v),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _roomNameController,
                        decoration: const InputDecoration(hintText: 'Room name'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: vm.currentRoom == null ? () async {
                        if (_roomNameController.text.isEmpty) return;
                        final deviceId = await DeviceIdService.instance.getDeviceId();
                        await vm.hostRoom(_roomNameController.text.trim(), deviceId);
                      } : null,
                      child: const Text('Host'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: vm.currentRoom == null ? () => vm.discoverRooms() : null,
                  child: const Text('Start Discovery'),
                ),
              ],
            ),
          ),
          Expanded(
            child: vm.currentRoom != null
                ? _currentRoomCard(vm.currentRoom!, vm)
                : _discoveredList(vm),
          ),
        ],
      ),
    );
  }

  Widget _currentRoomCard(ChatRoom room, GroupChatViewModel vm) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Room: ${room.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Status: ${room.status.name}'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GroupChatView())),
              child: const Text('Enter Chat'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: room.status == RoomStatus.active ? () async {
                      await vm.closeRoom();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room closed')));
                    } : null,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Stop Room'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async { await vm.leaveRoom(); Navigator.pop(context); },
                    child: const Text('Leave'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _discoveredList(GroupChatViewModel vm) {
    if (vm.discovered.isEmpty) {
      return const Center(child: Text('No rooms discovered yet'));
    }
    return ListView.builder(
      itemCount: vm.discovered.length,
      itemBuilder: (ctx, i) {
        final entry = vm.discovered[i];
        final id = entry['id']!;
        final name = entry['name'] ?? id;
        return ListTile(
          title: Text(name),
          subtitle: Text('Endpoint: $id'),
          trailing: ElevatedButton(
            onPressed: vm.currentRoom == null ? () => vm.joinEndpoint(id, name) : null,
            child: const Text('Join'),
          ),
        );
      },
    );
  }
}

class GroupChatView extends StatefulWidget {
  const GroupChatView({super.key});

  @override
  State<GroupChatView> createState() => _GroupChatViewState();
}

class _GroupChatViewState extends State<GroupChatView> {
  final _messageController = TextEditingController();

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupChatViewModel>();
    
    // If room is null (closed by host), navigate back to landing
    if (vm.currentRoom == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      });
    }
    
    final messages = vm.messages;
    final isClosed = vm.currentRoom?.status == RoomStatus.closed;
    return Scaffold(
      appBar: AppBar(
        title: Text(vm.currentRoom?.name ?? 'Room'),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.people),
                if (vm.peers.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${vm.peers.length + 1}',
                        style: const TextStyle(fontSize: 10, color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (ctx) => _buildUsersList(vm),
              );
            },
          ),
          FutureBuilder<String>(
            future: DeviceIdService.instance.getDeviceId(),
            builder: (ctx, snapshot) {
              final isHost = snapshot.hasData && vm.currentRoom != null && vm.currentRoom!.hostDeviceId == snapshot.data;
              return PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'leave') {
                    await vm.leaveRoom();
                    if (mounted) Navigator.pop(context);
                  } else if (value == 'close') {
                    await vm.closeRoom();
                  }
                },
                itemBuilder: (ctx) => [
                  if (isHost)
                    const PopupMenuItem(value: 'close', child: Text('Close Room'))
                  else
                    const PopupMenuItem(value: 'leave', child: Text('Leave Room')),
                ],
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Text(
                      'No messages yet. Start the conversation!',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    reverse: true,
                    itemCount: messages.length,
                    itemBuilder: (ctx, i) {
                      final m = messages[messages.length - 1 - i];
                      return FutureBuilder<String>(
                        future: DeviceIdService.instance.getDeviceId(),
                        builder: (ctx, snapshot) {
                          if (!snapshot.hasData) return const SizedBox.shrink();
                          final myDeviceId = snapshot.data!;
                          final isMe = m.senderDeviceId == myDeviceId;
                          return _buildMessageBubble(m, isMe);
                        },
                      );
                    },
                  ),
          ),
          _buildInput(vm, isClosed),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(GroupMessage m, bool isMe) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue,
              child: Text(
                m.senderName.isNotEmpty ? m.senderName[0].toUpperCase() : 'U',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 2),
                    child: Text(
                      m.senderName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isMe ? Colors.red : Colors.grey[300],
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isMe ? 16 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.body,
                        style: TextStyle(
                          fontSize: 15,
                          color: isMe ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatTime(m.timestamp),
                            style: TextStyle(
                              fontSize: 10,
                              color: isMe ? Colors.white70 : Colors.black54,
                            ),
                          ),
                          if (isMe) ...[
                            const SizedBox(width: 4),
                            Icon(
                              m.status == GroupMessageStatus.delivered
                                  ? Icons.done_all
                                  : m.status == GroupMessageStatus.sent
                                      ? Icons.done
                                      : Icons.access_time,
                              size: 12,
                              color: Colors.white70,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.green,
              child: Text(
                'Me'[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUsersList(GroupChatViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.people, color: Colors.blue, size: 28),
              const SizedBox(width: 12),
              Text(
                'Connected Users (${vm.peers.length + 1})',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 24),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green,
              child: Text(
                'Me'.substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: const Text('Me (Host)', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: FutureBuilder<String>(
              future: DeviceIdService.instance.getShortDeviceId(),
              builder: (context, snapshot) {
                return Text(snapshot.data ?? 'Loading...');
              },
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'HOST',
                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          ...vm.peers.map((peer) => ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue,
              child: Text(
                peer.displayName.substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(peer.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(peer.deviceId),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'MEMBER',
                style: TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildInput(GroupChatViewModel vm, bool disabled) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              enabled: !disabled,
              decoration: InputDecoration(
                hintText: disabled ? 'Room closed' : 'Message',
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: disabled ? null : () async {
              final text = _messageController.text;
              _messageController.clear();
              await vm.sendMessage(text);
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }
}