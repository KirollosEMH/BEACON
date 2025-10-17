import 'package:flutter/material.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';

class ProfilePage extends StatefulWidget { 
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  
  static const int _initialContactsToShow = 2;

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

  void _editField(String field, String currentValue) {
    final TextEditingController controller = TextEditingController(text: currentValue);
    final formKey = GlobalKey<FormState>();
    
    // Determine keyboard type based on field
    final TextInputType keyboardType = field == 'primary phone' 
        ? TextInputType.phone 
        : TextInputType.text;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $field'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: keyboardType,
            validator: field == 'primary phone' ? _validatePhone : _validateName,
            decoration: InputDecoration(
              labelText: field,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                setState(() {
                  if (field == 'name') {
                    user = User(
                      name: controller.text,
                      bloodType: user.bloodType,
                      primaryPhone: user.primaryPhone,
                      emergencyContacts: user.emergencyContacts,
                    );
                  } else if (field == 'primary phone') {
                    user = User(
                      name: user.name,
                      bloodType: user.bloodType,
                      primaryPhone: controller.text,
                      emergencyContacts: user.emergencyContacts,
                    );
                  }
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }


  void _addEmergencyContact() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Emergency Contact'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                autofocus: true,
                validator: _validateName,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                validator: _validatePhone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                setState(() {
                  final updatedContacts = List<EmergencyContact>.from(user.emergencyContacts);
                  updatedContacts.add(
                    EmergencyContact(
                      name: nameController.text,
                      phone: phoneController.text,
                    ),
                  );
                  user = User(
                    name: user.name,
                    bloodType: user.bloodType,
                    primaryPhone: user.primaryPhone,
                    emergencyContacts: updatedContacts,
                  );
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _deleteEmergencyContact(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact'),
        content: const Text('Are you sure you want to delete this emergency contact?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                final updatedContacts = List<EmergencyContact>.from(user.emergencyContacts);
                updatedContacts.removeAt(index);
                user = User(
                  name: user.name,
                  bloodType: user.bloodType,
                  primaryPhone: user.primaryPhone,
                  emergencyContacts: updatedContacts,
                );
              });
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryRed,
            ),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  void _showAllContactsBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          builder: (context, scrollController) => Container(
            decoration: const BoxDecoration(
              color: AppTheme.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // Drag handle
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.darkGray.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'All Emergency Contacts',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close),
                            color: AppTheme.darkGray,
                          ),
                        ],
                      ),
                      if (user.emergencyContacts.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Hold and drag to reorder',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.darkGray.withOpacity(0.7),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Scrollable contact list with reordering
                Expanded(
                  child: user.emergencyContacts.isEmpty
                      ? Center(
                          child: Text(
                            'No emergency contacts',
                            style: TextStyle(
                              color: AppTheme.darkGray,
                              fontSize: 16,
                            ),
                          ),
                        )
                      : ReorderableListView.builder(
                          scrollController: scrollController,
                          padding: const EdgeInsets.all(20),
                          itemCount: user.emergencyContacts.length,
                          onReorder: (oldIndex, newIndex) {
                            setState(() {
                              if (newIndex > oldIndex) {
                                newIndex -= 1;
                              }
                              final updatedContacts = List<EmergencyContact>.from(user.emergencyContacts);
                              final item = updatedContacts.removeAt(oldIndex);
                              updatedContacts.insert(newIndex, item);
                              user = User(
                                name: user.name,
                                bloodType: user.bloodType,
                                primaryPhone: user.primaryPhone,
                                emergencyContacts: updatedContacts,
                              );
                            });
                            // Update modal state
                            setModalState(() {});
                          },
                          itemBuilder: (context, index) => Padding(
                            key: ValueKey(user.emergencyContacts[index].phone + user.emergencyContacts[index].name + index.toString()),
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildEmergencyContactCard(
                              contact: user.emergencyContacts[index],
                              showDragHandle: true,
                              onDelete: () {
                                // Show confirmation dialog
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text('Delete Contact'),
                                    content: const Text('Are you sure you want to delete this emergency contact?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(dialogContext),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          // Close dialog first
                                          Navigator.pop(dialogContext);
                                          
                                          // Update state
                                          setState(() {
                                            final updatedContacts = List<EmergencyContact>.from(user.emergencyContacts);
                                            updatedContacts.removeAt(index);
                                            user = User(
                                              name: user.name,
                                              bloodType: user.bloodType,
                                              primaryPhone: user.primaryPhone,
                                              emergencyContacts: updatedContacts,
                                            );
                                          });
                                          
                                          // Update modal state
                                          setModalState(() {});
                                          
                                          // Close bottom sheet if no contacts left
                                          if (user.emergencyContacts.isEmpty) {
                                            Navigator.pop(context);
                                          }
                                        },
                                        style: TextButton.styleFrom(
                                          foregroundColor: AppTheme.primaryRed,
                                        ),
                                        child: const Text('Yes'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyContactCard({
    required EmergencyContact contact,
    required VoidCallback onDelete,
    bool showDragHandle = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.lightGray, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (showDragHandle)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                Icons.drag_handle,
                color: AppTheme.darkGray,
                size: 24,
              ),
            ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryRed,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.group,
              color: AppTheme.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  contact.phone,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.darkGray,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline,
              color: AppTheme.darkGray,
              size: 24,
            ),
            tooltip: 'Delete contact',
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return const BottomNavBar(currentIndex: 2);
  }

  Widget _buildUserProfileSection({VoidCallback? onEdit}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Profile Picture
        Center(
          child: GestureDetector(
            onTap: onEdit,
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primaryRed, width: 1),
                  ),
                  child: Icon(
                    Icons.person,
                    size: 60,
                    color: AppTheme.primaryRed
                  ),
                ),
                if (onEdit != null)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryRed,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 16,
                        color: AppTheme.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildTextInfoField({
      required String label,
      required String value,
      required VoidCallback onEdit,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.darkGray,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.veryLightGray,
              border: Border.all(color: AppTheme.lightGray, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.black,
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: Icon(
                    Icons.edit,
                    size: 20,
                    color: AppTheme.darkGray,
                  ),
                  tooltip: 'Edit $label',
                ),
              ],
            ),
          ),
        ],
      );
    }
  
  Widget _buildDropdownMenu({
    required String label,
    required String currentValue,
    required List<String> options,
    required ValueChanged<String?> onChanged, // callback for value change
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.darkGray,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.veryLightGray,
            border: Border.all(color: AppTheme.lightGray, width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                currentValue,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.black,
                ),
              ),
              IconButton(
                onPressed: () {
                  // Show dropdown menu when edit icon is clicked
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Select $label'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: options.map((String option) {
                          return ListTile(
                            title: Text(option),
                            onTap: () {
                              onChanged(option);
                              Navigator.pop(context);
                            },
                            selected: option == currentValue,
                            selectedTileColor: AppTheme.lightRed,
                          );
                        }).toList(),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  );
                },
                icon: Icon(
                  Icons.edit,
                  size: 20,
                  color: AppTheme.darkGray,
                ),
                tooltip: 'Edit $label',
              ),
            ],
          ),
        ),
      ],
    );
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
      bottomNavigationBar: _buildBottomNavigationBar(),
      body:  SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture
              _buildUserProfileSection(
                onEdit: () {
                  // TODO: Implement profile picture upload
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Edit profile picture')),
                  );
                },
              ),
              // Your Info Section
              const Text(
                'Your Info',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              // Name Field
              _buildTextInfoField(
                label: 'Your Name',
                value: user.name,
                onEdit: () => _editField('name', user.name),
              ),
              const SizedBox(height: 10),

              // Primary Phone Field
              _buildTextInfoField(
                label: 'Primary Phone',
                value: user.primaryPhone,
                onEdit: () => _editField('primary phone', user.primaryPhone),
              ),

              const SizedBox(height: 10),
              _buildDropdownMenu(
                label: 'Blood type',
                currentValue: user.bloodType,
                options: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
                onChanged: (newValue) {
                  if (newValue != null) {
                    setState(() {
                      user = User(
                        name: user.name,
                        bloodType: newValue,
                        primaryPhone: user.primaryPhone,
                        emergencyContacts: user.emergencyContacts,
                      );
                    });
                  }
                },
              ),
              const SizedBox(height: 10),
              // Emergency Contacts Section
              Row(
                children: [
                  const Text(
                    'Emergency Contacts',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _addEmergencyContact,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.lightGray, width: 1),
                      ),
                      child: Icon(
                        Icons.add,
                        size: 16,
                        color: AppTheme.lightGray,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // Emergency Contact Cards (limited view)
              ...List.generate(
                user.emergencyContacts.length > _initialContactsToShow 
                    ? _initialContactsToShow 
                    : user.emergencyContacts.length,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildEmergencyContactCard(
                    contact: user.emergencyContacts[index],
                    onDelete: () => _deleteEmergencyContact(index),
                  ),
                ),
              ),

              // Show More button
              if (user.emergencyContacts.length > _initialContactsToShow)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton.icon(
                    onPressed: _showAllContactsBottomSheet,
                    icon: const Icon(Icons.expand_more),
                    label: Text(
                      'Show ${user.emergencyContacts.length - _initialContactsToShow} more',
                      style: const TextStyle(fontSize: 14),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryRed,
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // Voice Command Text
              Center(
                child: Text(
                  'Say "join" or "send: Need assistance"',
                  style: TextStyle(
                    color: AppTheme.darkGray,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      )
    );
  }
}
