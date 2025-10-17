import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'chat.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredUsers = [];
  double _searchRange = 150.0; // Default search range in meters

  // Sample user data with distances
  final List<Map<String, dynamic>> users = [
    {'id': 1, 'name': 'User 1', 'distance': '30m'},   // Green - Close
    {'id': 2, 'name': 'User 2', 'distance': '90m'},   // Yellow - Medium
    {'id': 3, 'name': 'User 3', 'distance': '120m'},  // Yellow - Medium
    {'id': 4, 'name': 'User 4', 'distance': '250m'},  // Red - Far
  ];

  @override
  void initState() {
    super.initState();
    _filteredUsers = users;
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterUsers);
    _searchController.dispose();
    super.dispose();
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = users;
      } else {
        _filteredUsers = users.where((user) {
          final userName = (user['name'] ?? '').toString().toLowerCase();
          return userName.contains(query);
        }).toList();
      }
    });
  }

  void _navigateToChat(String userName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatCustom(userName: userName),
      ),
    );
  }

  void _prepareMessage(String userName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Preparing message for $userName'),
        backgroundColor: AppTheme.primaryRed,
      ),
    );
  }

  void _showRangeSlider() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        double tempRange = _searchRange;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                'Adjust Search Range',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${tempRange.round()} meters',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryRed,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceLg),
                  Slider(
                    value: tempRange,
                    min: 50,
                    max: 500,
                    divisions: 45,
                    activeColor: AppTheme.primaryRed,
                    inactiveColor: AppTheme.lightRed,
                    label: '${tempRange.round()}m',
                    onChanged: (value) {
                      setState(() {
                        tempRange = value;
                      });
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Min: 50m',
                        style: AppTheme.caption,
                      ),
                      Text(
                        'Max: 500m',
                        style: AppTheme.caption,
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _searchRange = tempRange;
                    });
                    this.setState(() {});
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Search range set to ${tempRange.round()}m'),
                        backgroundColor: AppTheme.primaryRed,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryRed,
                  ),
                  child: const Text(
                    'Apply',
                    style: TextStyle(color: AppTheme.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Function to determine badge color based on distance
  Color _getDistanceColor(String distance) {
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
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  
                  // Search Bar
                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: AppTheme.veryLightGray,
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
                                hintText: 'Search for a User',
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
                  
                  const SizedBox(width: AppTheme.spaceSm),
                  
                  // Signal Icon Button
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFA5D6A7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.wifi, size: 28),
                      color: AppTheme.textPrimary,
                      onPressed: _showRangeSlider,
                    ),
                  ),
                ],
              ),
            ),
            
            // Users Grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
                child: _filteredUsers.isEmpty
                    ? Center(
                        child: Text(
                          'No users found',
                          style: AppTheme.subtitle,
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppTheme.spaceLg,
                          mainAxisSpacing: AppTheme.spaceLg,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: _filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = _filteredUsers[index];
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
                      color: const Color(0xFFFFAB91),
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
                    color: badgeColor,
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
          
          // Chat Button (Lighter shade of red)
          GestureDetector(
            onTap: () => _navigateToChat(userName),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: AppTheme.spaceSm,
              ),
              decoration: BoxDecoration(
                color: AppTheme.lightRed, // Lighter shade of red
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: const Text(
                'CHAT',
                style: TextStyle(
                  color: AppTheme.darkRed, // Dark red text for contrast
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: AppTheme.spaceSm),
          
          // Prepare Message Button (Theme primary red)
          GestureDetector(
            onTap: () => _prepareMessage(userName),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: AppTheme.spaceSm,
              ),
              decoration: BoxDecoration(
                color: AppTheme.primaryRed, // Theme primary red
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
