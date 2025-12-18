import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';
import '../database/viewmodels/user_viewmodel.dart';
import 'room_chat.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final TextEditingController _roomNameController = TextEditingController();
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    // Load user data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserViewModel>().loadUser();
    });
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    super.dispose();
  }

  Future<void> _createRoom() async {
    if (_roomNameController.text.trim().isEmpty) {
      _showSnackBar("Please enter a room name");
      return;
    }

    final userViewModel = context.read<UserViewModel>();
    
    // Check if user is loaded
    if (userViewModel.user == null) {
      _showSnackBar("Please set up your profile first");
      return;
    }

    setState(() {
      _isCreating = true;
    });

    final roomViewModel = context.read<RoomViewModel>();
    
    try {
      // Add a timeout to prevent infinite waiting
      bool success = await roomViewModel.createRoom(
        _roomNameController.text.trim(),
        userViewModel.user!.name,
        userViewModel.user!.primaryPhone,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint("Create room timed out");
          return false;
        },
      );

      if (!mounted) return;
      
      setState(() {
        _isCreating = false;
      });

      if (success) {
        // Navigate to room chat
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const RoomChatScreen(),
          ),
        );
      } else {
        _showSnackBar("Failed to create room. Please check permissions and try again.");
      }
    } catch (e) {
      debugPrint("Error creating room: $e");
      if (!mounted) return;
      setState(() {
        _isCreating = false;
      });
      _showSnackBar("Error creating room. Please try again.");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.primaryRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Create Room',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icon
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_circle_outline,
                    size: 60,
                    color: AppTheme.primaryRed,
                  ),
                ),
              ),

              const SizedBox(height: AppTheme.spaceXxl),

              // Title
              const Text(
                'Initiate Emergency\nCommunication',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppTheme.spaceXl),

              // Room Name Input
              TextField(
                controller: _roomNameController,
                decoration: InputDecoration(
                  labelText: 'Room Name',
                  hintText: 'e.g., Emergency Zone A',
                  prefixIcon: const Icon(Icons.meeting_room, color: AppTheme.primaryRed),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    borderSide: const BorderSide(color: AppTheme.lightGray),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    borderSide: const BorderSide(color: AppTheme.lightGray),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    borderSide: const BorderSide(color: AppTheme.primaryRed, width: 2),
                  ),
                  filled: true,
                  fillColor: AppTheme.veryLightGray,
                ),
                enabled: !_isCreating,
              ),

              const SizedBox(height: AppTheme.spaceLg),

              // Display current user name
              Consumer<UserViewModel>(
                builder: (context, userViewModel, child) {
                  if (userViewModel.user != null) {
                    return Container(
                      padding: const EdgeInsets.all(AppTheme.spaceMd),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryRed.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        border: Border.all(
                          color: AppTheme.primaryRed.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person,
                            color: AppTheme.primaryRed,
                          ),
                          const SizedBox(width: AppTheme.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Hosting as:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                Text(
                                  userViewModel.user!.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              const SizedBox(height: AppTheme.spaceXxl),

              // Create Button
              ElevatedButton(
                onPressed: _isCreating ? null : _createRoom,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryRed,
                  foregroundColor: AppTheme.white,
                  padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLg),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  elevation: 0,
                ),
                child: _isCreating
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.white),
                        ),
                      )
                    : const Text(
                        'Create Room',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),

              const SizedBox(height: AppTheme.spaceLg),

              // Info text
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  border: Border.all(
                    color: AppTheme.primaryRed.withOpacity(0.2),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppTheme.primaryRed,
                      size: 20,
                    ),
                    SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: Text(
                        'Once created, nearby devices will be able to discover and join your room. You can accept or reject connection requests.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.spaceXxl),
            ],
          ),
        ),
      ),
    );
  }
}
