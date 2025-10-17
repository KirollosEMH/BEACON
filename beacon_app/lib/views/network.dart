import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.white,
      body: SafeArea(
        child: Center(
          child: Text(
            'Network',
            style: TextStyle(color: AppTheme.textPrimary),
          ),
        ),
      ),
    );
  }
}
