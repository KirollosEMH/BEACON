import 'package:flutter/material.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';

class ProfilePage extends StatefulWidget { 
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  // Sample user data
  User user = User(
    name: 'Mohsen Madkour',
    bloodType: 'A+',
    primaryPhone: '+20 123 456 7890',
    emergencyContacts: [
      EmergencyContact(name: 'Ambulance', phone: '123'),
      EmergencyContact(name: 'Police', phone: '122'),
      EmergencyContact(name: 'Fire Department', phone: '180'),
      EmergencyContact(name: 'Dad', phone: '+20 100 123 4567'),
      EmergencyContact(name: 'Mom', phone: '+20 100 765 4321'),
    ],
  );

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a name';
    }
    // check if name contains only letters and spaces
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
      return 'Letters are only allowed';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a phone number';
    }
    // phone number validation
    if (!RegExp(r'^\+?[0-9\s\-]{7,15}$').hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(0, 255, 255, 255),
        title: const Text(
          'User Profile',
          style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
        ),
        elevation: 0,
      ),
    );
  }
}
