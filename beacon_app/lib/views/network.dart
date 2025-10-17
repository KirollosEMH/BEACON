import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Sample user data with distances
  final List<Map<String, dynamic>> users = [
    {'id': 1, 'name': 'User 1', 'distance': '30m'},   // Green - Close
    {'id': 2, 'name': 'User 2', 'distance': '90m'},   // Yellow - Medium
    {'id': 3, 'name': 'User 3', 'distance': '120m'},  // Yellow - Medium
    {'id': 4, 'name': 'User 4', 'distance': '250m'},  // Red - Far
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToChat(String userName) {
    Navigator.pushNamed(
      context,
      '/chat',
      arguments: {'userName': userName},
    );
  }

  void _prepareMessage(String userName) {
    // Handle prepare message functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Preparing message for $userName'),
        backgroundColor: AppTheme.primaryRed,
      ),
    );
  }

  // Function to determine badge color based on distance
  Color _getDistanceColor(String distance) {
    // Extract the numeric value from distance string (e.g., "25m" -> 25)
    final numericDistance = int.tryParse(distance.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    
    if (numericDistance <= 50) {
      return AppTheme.success; // Green for close (0-50m)
    } else if (numericDistance <= 150) {
      return AppTheme.warning; // Yellow for medium (51-150m)
    } else {
      return AppTheme.error; // Red for far (>150m)
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar with back button and signal icon
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceLg),
              child: Row(
                children: [
                  // Back Button
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    color: AppTheme.textPrimary,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  
                  // Search Bar
                  Expanded(
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.primaryRed,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 16,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Search for a User',
                                hintStyle: TextStyle(
                                  color: AppTheme.textHint,
                                  fontSize: 16,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.search,
                            color: AppTheme.textHint,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: AppTheme.spaceSm),
                  
                  // Signal Icon Button
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFA5D6A7), // Light green
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.wifi, size: 28),
                      color: AppTheme.textPrimary,
                      onPressed: () {
                        // Handle signal button press
                      },
                    ),
                  ),
                ],
              ),
            ),
            
            // Users Grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppTheme.spaceLg,
                    mainAxisSpacing: AppTheme.spaceLg,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return _buildUserCard(
                      user['name'] ?? 'User',
                      user['distance'] ?? '0m',
                    );
                  },
                ),
              ),
            ),
            
            // Voice Command Button at bottom
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceXl),
              child: Column(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFAB91), // Light coral/salmon color
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFAB91).withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.mic, size: 32),
                      color: AppTheme.white,
                      onPressed: () {
                        // Handle voice command
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Voice command activated'),
                            backgroundColor: AppTheme.primaryRed,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  const Text(
                    'Say: "join" or "send: Need assistance"',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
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

  Widget _buildUserCard(String userName, String distance) {
    final badgeColor = _getDistanceColor(distance);
    
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowMd,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // WiFi Icon with Distance Badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.veryLightGray, width: 2),
                ),
                child: const Icon(
                  Icons.wifi,
                  size: 32,
                  color: AppTheme.textPrimary,
                ),
              ),
              // Distance Badge
              Positioned(
                top: -8,
                right: -15,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor, // Dynamic color based on distance
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: badgeColor.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    distance,
                    style: const TextStyle(
                      color: AppTheme.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppTheme.spaceMd),
          
          // User Name
          Text(
            userName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          
          const SizedBox(height: AppTheme.spaceSm),
          
          // Chat Button
          GestureDetector(
            onTap: () => _navigateToChat(userName),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceLg,
                vertical: AppTheme.spaceXs,
              ),
              decoration: BoxDecoration(
                color: AppTheme.darkGray,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: const Text(
                'Chat',
                style: TextStyle(
                  color: AppTheme.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: AppTheme.spaceSm),
          
          // Prepare Message Button
          GestureDetector(
            onTap: () => _prepareMessage(userName),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: AppTheme.spaceSm,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF64B5F6), // Light blue
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: const Text(
                'PREPARE A MESSAGE',
                style: TextStyle(
                  color: AppTheme.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
