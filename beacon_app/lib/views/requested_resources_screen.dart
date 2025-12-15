import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';
import '../database/models/resource_model.dart';
import 'room_chat.dart';

class RequestedResourcesScreen extends StatelessWidget {
  const RequestedResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryRed,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Requested Resources',
          style: TextStyle(
            color: AppTheme.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<RoomViewModel>(
        builder: (context, roomViewModel, child) {
          if (!roomViewModel.isRoomActive) {
            return _buildEmptyState(
              icon: Icons.chat_bubble_outline,
              title: 'Not in a Room',
              message: 'Join or create a room to see resource requests',
            );
          }

          // Show only resources requested by OTHERS (not your own)
          final requestedResources = roomViewModel.othersRequestedResources;

          if (requestedResources.isEmpty) {
            return _buildEmptyState(
              icon: Icons.help_outline,
              title: 'No Requests From Others',
              message: 'Resource requests from other participants will appear here',
            );
          }

          // Reverse to show newest first
          final reversedResources = requestedResources.reversed.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            itemCount: reversedResources.length,
            itemBuilder: (context, index) {
              final resource = reversedResources[index];
              return _ResourceRequestCard(resource: resource);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: AppTheme.mediumGray,
          ),
          const SizedBox(height: AppTheme.spaceLg),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceXxl),
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResourceRequestCard extends StatelessWidget {
  final ResourceModel resource;

  const _ResourceRequestCard({required this.resource});

  IconData _getCategoryIcon() {
    switch (resource.category?.toLowerCase()) {
      case 'medical':
        return Icons.monitor_heart;
      case 'shelter':
        return Icons.house_rounded;
      case 'food':
        return Icons.restaurant;
      default:
        return Icons.category;
    }
  }

  Color _getCategoryColor() {
    switch (resource.category?.toLowerCase()) {
      case 'medical':
        return AppTheme.error;
      case 'shelter':
        return AppTheme.info;
      case 'food':
        return AppTheme.success;
      default:
        return AppTheme.mediumGray;
    }
  }

  Color _getUrgencyColor(String? urgency) {
    switch (urgency?.toLowerCase()) {
      case 'high':
        return AppTheme.error;
      case 'normal':
        return AppTheme.warning;
      case 'low':
        return AppTheme.success;
      default:
        return AppTheme.mediumGray;
    }
  }

  String _getUrgencyLabel(String? urgency) {
    return urgency?.toUpperCase() ?? 'NORMAL';
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor();
    
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        side: BorderSide(
          color: categoryColor.withOpacity(0.2),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and category
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  child: Icon(
                    _getCategoryIcon(),
                    color: categoryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (resource.item != null && resource.item!.isNotEmpty)
                        Text(
                          resource.item!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'Needed: ${resource.quantity}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Category badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceMd,
                    vertical: AppTheme.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    resource.category?.toUpperCase() ?? 'OTHER',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spaceMd),

            // Urgency badge
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: AppTheme.spaceXs,
              ),
              decoration: BoxDecoration(
                color: _getUrgencyColor(resource.description).withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(
                  color: _getUrgencyColor(resource.description),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.priority_high,
                    size: 16,
                    color: _getUrgencyColor(resource.description),
                  ),
                  const SizedBox(width: AppTheme.spaceXs),
                  Text(
                    'URGENCY: ${_getUrgencyLabel(resource.description)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getUrgencyColor(resource.description),
                    ),
                  ),
                ],
              ),
            ),

            if (resource.description != null && resource.description!.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spaceMd),
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: AppTheme.veryLightGray,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Text(
                  resource.description!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],

            const SizedBox(height: AppTheme.spaceMd),

            // Requested by section
            Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: AppTheme.spaceXs),
                Text(
                  'Requested by: ${resource.deviceName ?? 'Unknown'}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spaceMd),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showOfferHelpDialog(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.warning,
                      foregroundColor: AppTheme.white,
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMd),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.volunteer_activism, size: 20),
                    label: const Text(
                      'Offer Help',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showContactDialog(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.info,
                      side: const BorderSide(color: AppTheme.info),
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMd),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline, size: 20),
                    label: const Text(
                      'Contact',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showOfferHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Offer Help'),
        content: Text('Offer ${resource.type} to ${resource.deviceName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final roomViewModel = Provider.of<RoomViewModel>(context, listen: false);
              try {
                await roomViewModel.offerHelpForRequest(resource);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Help offered for ${resource.type}. Message sent to room chat.'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to offer help: $e'),
                      backgroundColor: AppTheme.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.warning,
            ),
            child: const Text('Offer'),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Requester'),
        content: const Text('How would you like to contact the requester?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Check if phone number is available
              final phoneNumber = resource.senderPhoneNumber;
              if (phoneNumber == null || phoneNumber.isEmpty) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Phone number not available for this resource'),
                      backgroundColor: AppTheme.error,
                    ),
                  );
                }
                return;
              }
              
              try {
                final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
                if (await canLaunchUrl(phoneUri)) {
                  await launchUrl(phoneUri, mode: LaunchMode.externalApplication);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cannot make phone calls on this device'),
                        backgroundColor: AppTheme.error,
                      ),
                    );
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error making call: $e'),
                      backgroundColor: AppTheme.error,
                    ),
                  );
                }
              }
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.phone, size: 18),
                SizedBox(width: 8),
                Text('Phone'),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RoomChatScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.info,
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chat, size: 18),
                SizedBox(width: 8),
                Text('Group Chat'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
