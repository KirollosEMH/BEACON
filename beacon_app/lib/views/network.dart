import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';
import 'room_chat.dart';

class NetworkScreen extends StatefulWidget {
  final String userName;
  final String phoneNumber;
  
  const NetworkScreen({
    super.key,
    required this.userName,
    required this.phoneNumber,
  });

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isDiscovering = false;
  late RoomViewModel _roomViewModel;

  @override
  void initState() {
    super.initState();
    _startDiscovery();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _roomViewModel = context.read<RoomViewModel>();
  }

  Future<void> _startDiscovery() async {
    setState(() {
      _isDiscovering = true;
    });

    final roomViewModel = context.read<RoomViewModel>();
    bool success = await roomViewModel.startDiscovery(widget.userName, widget.phoneNumber);

    if (!success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to start discovery. Please check permissions.'),
          backgroundColor: AppTheme.primaryRed,
        ),
      );
    }

    setState(() {
      _isDiscovering = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    // Stop discovery when leaving screen
    _roomViewModel.stopDiscovery();
    super.dispose();
  }

  Future<void> _joinRoom(String endpointId, String roomName) async {
    final roomViewModel = context.read<RoomViewModel>();
    
    await roomViewModel.joinRoom(endpointId, roomName);
    
    if (!mounted) return;
    
    // Navigate to room chat
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const RoomChatScreen(),
      ),
    );
  }

  void _refreshDiscovery() {
    context.read<RoomViewModel>().stopDiscovery();
    _startDiscovery();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RoomViewModel>(
      builder: (context, roomViewModel, child) {
        final discoveredRooms = roomViewModel.discoveredEndpoints;
        final filteredRooms = _searchController.text.isEmpty
            ? discoveredRooms
            : Map.fromEntries(
                discoveredRooms.entries.where((entry) =>
                    entry.value.toLowerCase().contains(_searchController.text.toLowerCase())),
              );

        return Scaffold(
          backgroundColor: AppTheme.white,
          appBar: AppBar(
            backgroundColor: AppTheme.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Available Rooms',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              if (_isDiscovering)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(right: 16.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
                      ),
                    ),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppTheme.primaryRed),
                  onPressed: _refreshDiscovery,
                ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(AppTheme.spaceLg),
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppTheme.veryLightGray,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: AppTheme.lightGray,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            style: const TextStyle(color: AppTheme.textPrimary),
                            decoration: const InputDecoration(
                              hintText: 'Search for a room',
                              hintStyle: TextStyle(
                                color: AppTheme.textHint,
                                fontSize: 16,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: AppTheme.spaceLg,
                                vertical: 14,
                              ),
                            ),
                            onChanged: (value) => setState(() {}),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(right: AppTheme.spaceMd),
                          child: Icon(
                            Icons.search,
                            color: AppTheme.textHint,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Rooms List
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
                    child: filteredRooms.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 64,
                                  color: AppTheme.mediumGray,
                                ),
                                const SizedBox(height: AppTheme.spaceLg),
                                Text(
                                  _isDiscovering
                                      ? 'Searching for rooms...'
                                      : 'No rooms found',
                                  style: AppTheme.subtitle,
                                ),
                                const SizedBox(height: AppTheme.spaceMd),
                                Text(
                                  'Make sure someone is advertising a room nearby',
                                  style: AppTheme.caption,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredRooms.length,
                            itemBuilder: (context, index) {
                              final entry = filteredRooms.entries.elementAt(index);
                              return _buildRoomCard(entry.key, entry.value);
                            },
                          ),
                  ),
                ),

                // Info text at bottom
                Padding(
                  padding: const EdgeInsets.all(AppTheme.spaceXl),
                  child: Text(
                    'Tap on a room to join the emergency communication',
                    style: AppTheme.caption,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoomCard(String endpointId, String roomName) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowMd,
        border: Border.all(color: AppTheme.lightGray, width: 1),
      ),
      child: InkWell(
        onTap: () => _joinRoom(endpointId, roomName),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Row(
            children: [
              // Room Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.meeting_room,
                  size: 30,
                  color: AppTheme.primaryRed,
                ),
              ),

              const SizedBox(width: AppTheme.spaceLg),

              // Room Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      roomName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppTheme.spaceXs),
                    Row(
                      children: [
                        Icon(
                          Icons.wifi,
                          size: 16,
                          color: AppTheme.success,
                        ),
                        const SizedBox(width: AppTheme.spaceXs),
                        const Text(
                          'Available',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Join Arrow
              const Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.primaryRed,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
