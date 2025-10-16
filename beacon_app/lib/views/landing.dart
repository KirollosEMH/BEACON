import 'package:flutter/material.dart';
// import '../widgets/bottom_nav_bar.dart';
import 'network.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            // _buildTopBar(),

            // Main Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // BEACON Branding
                    // _buildBranding(),

                    const SizedBox(height: 32),

                    // Join Card
                    // _buildActionCard(
                    //   title: 'Join',
                    //   subtitle: 'join an existing emergency\ncommunication',
                    //   icon: Icons.group_add,
                    //   onTap: () {
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(
                    //         builder: (context) => const NetworkPage(),
                    //       ),
                    //     );
                    //   },
                    // ),

                    const SizedBox(height: 24),

                    // Initiate Card
                    // _buildActionCard(
                    //   title: 'Initiate',
                    //   subtitle: 'Start a new\ncommunication',
                    //   icon: Icons.add,
                    //   onTap: () {
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(
                    //         builder: (context) => const NetworkPage(),
                    //       ),
                    //     );
                    //   },
                    // ),

                    const Spacer(),

                    // Bottom hint text
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        'Say: "join" or "send: Need assistance"',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // Bell icon with notification badge
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[400],
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                ),
              ),
            ],
          ),

          const SizedBox(width: 12),

          // Nearby Devices info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nearby Devices',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey[700]),
                    const SizedBox(width: 4),
                    Text(
                      '10 Devices',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bell icon (right side)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: Colors.black87,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  
}
