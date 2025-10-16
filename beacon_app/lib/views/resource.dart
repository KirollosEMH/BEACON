import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';

class ResourcePage extends StatelessWidget {
  const ResourcePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Resources'),
        backgroundColor: Colors.red[400],
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Resources Page',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }
}
