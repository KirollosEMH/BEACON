import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../database/viewmodels/user_viewmodel.dart';
import '../database/models/user_model.dart';
import 'debug_database.dart';

class ProfilePage extends StatefulWidget { 
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  
  static const int _initialContactsToShow = 2;
  final ImagePicker _imagePicker = ImagePicker();
  String? _profilePicturePath;
  static const String _profilePicKey = 'user_profile_picture_path';

  @override
  void initState() {
    super.initState();
    _loadProfilePicture();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final viewModel = Provider.of<UserViewModel>(context, listen: false);
      await viewModel.loadUser();
      
      if (viewModel.user == null) {
        await viewModel.createUser('Guest User', 'O+', '');
      }
    });
  }

  Future<void> _loadProfilePicture() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final path = prefs.getString(_profilePicKey);
      debugPrint('[Profile] Loading profile picture from: $path');
      
      if (path != null && path.isNotEmpty) {
        final file = File(path);
        if (await file.exists()) {
          if (mounted) {
            setState(() => _profilePicturePath = path);
          }
          debugPrint('[Profile] Profile picture loaded successfully');
        } else {
          debugPrint('[Profile] Profile picture file does not exist at: $path');
        }
      } else {
        debugPrint('[Profile] No profile picture path stored');
      }
    } catch (e) {
      debugPrint('[Profile] Error loading profile picture: $e');
    }
  }

  Future<void> _pickProfilePicture(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 512,
        maxHeight: 512,
      );
      
      if (pickedFile != null) {
        // Save to app documents directory (persistent storage)
        final appDir = await getApplicationDocumentsDirectory();
        final profileDir = Directory('${appDir.path}/profile');
        if (!await profileDir.exists()) {
          await profileDir.create(recursive: true);
        }
        
        // Use timestamp to force refresh
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final newPath = '${profileDir.path}/profile_picture_$timestamp.jpg';
        
        // Copy the file to permanent location
        final savedFile = await File(pickedFile.path).copy(newPath);
        debugPrint('[Profile] Profile picture saved to: ${savedFile.path}');
        
        // Save path to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_profilePicKey, newPath);
        debugPrint('[Profile] Profile picture path saved to SharedPreferences');
        
        setState(() => _profilePicturePath = newPath);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile picture updated'),
              backgroundColor: AppTheme.success,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('[Profile] Error picking profile picture: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update profile picture'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  void _showProfilePictureOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        decoration: const BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.lightGray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            const Text(
              'Profile Picture',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPictureOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: () {
                    Navigator.pop(context);
                    _pickProfilePicture(ImageSource.camera);
                  },
                ),
                _buildPictureOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () {
                    Navigator.pop(context);
                    _pickProfilePicture(ImageSource.gallery);
                  },
                ),
                if (_profilePicturePath != null)
                  _buildPictureOption(
                    icon: Icons.delete,
                    label: 'Remove',
                    isDestructive: true,
                    onTap: () async {
                      Navigator.pop(context);
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.remove(_profilePicKey);
                      setState(() => _profilePicturePath = null);
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceLg),
          ],
        ),
      ),
    );
  }

  Widget _buildPictureOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isDestructive 
                  ? AppTheme.error.withOpacity(0.1) 
                  : AppTheme.primaryRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon, 
              color: isDestructive ? AppTheme.error : AppTheme.primaryRed, 
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isDestructive ? AppTheme.error : AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }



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
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final viewModel = Provider.of<UserViewModel>(context, listen: false);
                
                if (viewModel.user == null) {
                  if (field == 'name') {
                    await viewModel.createUser(controller.text, 'O+', '');
                  } else if (field == 'primary phone') {
                    await viewModel.createUser('Guest User', 'O+', controller.text);
                  }
                } else {
                  final currentUser = viewModel.user!;
                  await viewModel.updateUser(
                    field == 'name' ? controller.text : currentUser.name,
                    currentUser.bloodType,
                    field == 'primary phone' ? controller.text : currentUser.primaryPhone,
                  );
                }
                
                if (mounted) {
                  Navigator.pop(context);
                }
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
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final viewModel = Provider.of<UserViewModel>(context, listen: false);
                
                if (viewModel.user != null) {
                  await viewModel.addEmergencyContact(
                    nameController.text,
                    phoneController.text,
                  );
                }
                
                if (mounted) {
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _deleteEmergencyContact(int index) {
    final viewModel = Provider.of<UserViewModel>(context, listen: false);
    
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
            onPressed: () async {
              if (viewModel.emergencyContacts.length > index) {
                final contactId = viewModel.emergencyContacts[index].id;
                if (contactId != null) {
                  await viewModel.deleteEmergencyContact(contactId);
                }
              }
              if (mounted) {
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
  }

  void _showAllContactsBottomSheet() {
    final viewModel = Provider.of<UserViewModel>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Consumer<UserViewModel>(
        builder: (context, vm, child) {
          return DraggableScrollableSheet(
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
                      if (vm.emergencyContacts.isNotEmpty)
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
                  child: vm.emergencyContacts.isEmpty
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
                          itemCount: vm.emergencyContacts.length,
                          onReorder: (oldIndex, newIndex) async {
                            await viewModel.reorderEmergencyContacts(oldIndex, newIndex);
                          },
                          itemBuilder: (context, index) => Padding(
                            key: ValueKey(vm.emergencyContacts[index].phone + vm.emergencyContacts[index].name + index.toString()),
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildEmergencyContactCard(
                              contact: vm.emergencyContacts[index],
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
                                        onPressed: () async {
                                          Navigator.pop(dialogContext);
                                          
                                          if (vm.emergencyContacts.length > index) {
                                            final contactId = vm.emergencyContacts[index].id;
                                            if (contactId != null) {
                                              await viewModel.deleteEmergencyContact(contactId);
                                              
                                              if (vm.emergencyContacts.isEmpty && context.mounted) {
                                                Navigator.pop(context);
                                              }
                                            }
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
          );
        },
      ),
    );
  }

  Widget _buildEmergencyContactCard({
    required EmergencyContactModel contact,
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
          // Call button
          IconButton(
            onPressed: () => _callContact(contact.phone),
            icon: Icon(
              Icons.call,
              color: AppTheme.success,
              size: 24,
            ),
            tooltip: 'Call ${contact.name}',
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

  Future<void> _callContact(String phoneNumber) async {
    // Clean the phone number (remove spaces, dashes, etc.)
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri phoneUri = Uri(scheme: 'tel', path: cleanedNumber);
    
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open phone dialer'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error launching phone: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to make call'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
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
                    border: Border.all(color: AppTheme.primaryRed, width: 2),
                    color: AppTheme.veryLightGray,
                  ),
                  child: _profilePicturePath != null
                      ? ClipOval(
                          child: Image.file(
                            File(_profilePicturePath!),
                            fit: BoxFit.cover,
                            width: 100,
                            height: 100,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.person,
                                size: 60,
                                color: AppTheme.primaryRed,
                              );
                            },
                          ),
                        )
                      : const Icon(
                          Icons.person,
                          size: 60,
                          color: AppTheme.primaryRed,
                        ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.white, width: 2),
                    ),
                    child: Icon(
                      _profilePicturePath != null ? Icons.edit : Icons.camera_alt,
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
    return Consumer<UserViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppTheme.white,
          appBar: AppBar(
            backgroundColor: const Color.fromARGB(0, 255, 255, 255),
            title: const Text(
              'User Profile',
              style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
            ),
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.bug_report, color: AppTheme.primaryRed),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DebugDatabaseScreen(),
                    ),
                  );
                },
                tooltip: 'Database Debug',
              ),
            ],
          ),
          bottomNavigationBar: _buildBottomNavigationBar(),
          body: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture
              _buildUserProfileSection(
                onEdit: _showProfilePictureOptions,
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
                value: viewModel.user?.name ?? '',
                onEdit: () => _editField('name', viewModel.user?.name ?? ''),
              ),
              const SizedBox(height: 10),

              // Primary Phone Field
              _buildTextInfoField(
                label: 'Primary Phone',
                value: viewModel.user?.primaryPhone ?? '',
                onEdit: () => _editField('primary phone', viewModel.user?.primaryPhone ?? ''),
              ),

              const SizedBox(height: 10),
              _buildDropdownMenu(
                label: 'Blood type',
                currentValue: viewModel.user?.bloodType ?? 'O+',
                options: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
                onChanged: (newValue) async {
                  if (newValue != null) {
                    final viewModel = Provider.of<UserViewModel>(context, listen: false);
                    if (viewModel.user != null) {
                      await viewModel.updateUser(
                        viewModel.user!.name,
                        newValue,
                        viewModel.user!.primaryPhone,
                      );
                    }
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
                viewModel.emergencyContacts.length > _initialContactsToShow 
                    ? _initialContactsToShow 
                    : viewModel.emergencyContacts.length,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildEmergencyContactCard(
                    contact: viewModel.emergencyContacts[index],
                    onDelete: () => _deleteEmergencyContact(index),
                  ),
                ),
              ),

              // Show More button
              if (viewModel.emergencyContacts.length > _initialContactsToShow)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton.icon(
                    onPressed: _showAllContactsBottomSheet,
                    icon: const Icon(Icons.expand_more),
                    label: Text(
                      'Show ${viewModel.emergencyContacts.length - _initialContactsToShow} more',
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
          ),
        );
      },
    );
  }
}
