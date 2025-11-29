import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/viewmodels/group_chat_viewmodel.dart';
import 'room_list_view.dart';

class RoomDiscoverView extends StatefulWidget {
  final double searchRange;
  const RoomDiscoverView({super.key, this.searchRange = 150.0});

  @override
  State<RoomDiscoverView> createState() => _RoomDiscoverViewState();
}

class _RoomDiscoverViewState extends State<RoomDiscoverView> {
  @override
  void initState() {
    super.initState();
    // discovery started by caller
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupChatViewModel>();
    final hasDiscoveredRooms = vm.discovered.isNotEmpty;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Rooms'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                'Range: ${widget.searchRange.round()}m',
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: hasDiscoveredRooms
          ? ListView.builder(
              itemCount: vm.discovered.length,
              itemBuilder: (ctx, i) {
                final entry = vm.discovered[i];
                final id = entry['id']!;
                final name = entry['name'] ?? id;
                return ListTile(
                  title: Text(name),
                  subtitle: Text('Endpoint: $id'),
                  trailing: ElevatedButton(
                    onPressed: () async {
                      try {
                        // Leave any existing room first
                        if (vm.currentRoom != null) {
                          await vm.leaveRoom();
                        }
                        await vm.joinEndpoint(id, name);
                        
                        // Give the connection time to establish
                        await Future.delayed(const Duration(milliseconds: 500));
                        
                        if (!mounted || !context.mounted) return;
                        
                        // Navigate to chat screen, replacing discovery
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const GroupChatView(),
                          ),
                        );
                      } catch (e) {
                        if (!mounted || !context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to join: $e')),
                        );
                      }
                    },
                    child: const Text('Join'),
                  ),
                );
              },
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  const Text(
                    'Searching for nearby rooms...',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Make sure the host is advertising',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
    );
  }
}