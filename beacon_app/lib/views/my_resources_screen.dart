import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';
import '../database/models/resource_model.dart';

class MyResourcesScreen extends StatelessWidget {
  const MyResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.white,
        appBar: AppBar(
          backgroundColor: AppTheme.primaryRed,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'My Resources',
            style: TextStyle(
              color: AppTheme.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottom: const TabBar(
            indicatorColor: AppTheme.white,
            labelColor: AppTheme.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'My Offers'),
              Tab(text: 'My Requests'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _MyOffersTab(),
            _MyRequestsTab(),
          ],
        ),
      ),
    );
  }
}

class _MyOffersTab extends StatelessWidget {
  const _MyOffersTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<RoomViewModel>(
      builder: (context, roomViewModel, child) {
        if (!roomViewModel.isRoomActive) {
          return _buildEmptyState(
            icon: Icons.chat_bubble_outline,
            title: 'Not in a Room',
            message: 'Join or create a room to manage your offers',
          );
        }

        final myOffers = roomViewModel.myOfferedResources;

        if (myOffers.isEmpty) {
          return _buildEmptyState(
            icon: Icons.volunteer_activism,
            title: 'No Offers Yet',
            message: 'You haven\'t offered any resources yet',
          );
        }

        // Reverse to show newest first
        final reversedOffers = myOffers.reversed.toList();

        return ListView.builder(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          itemCount: reversedOffers.length,
          itemBuilder: (context, index) {
            final resource = reversedOffers[index];
            return _MyResourceCard(
              resource: resource,
              isOffer: true,
              onDelete: () => _deleteOffer(context, roomViewModel, resource),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteOffer(BuildContext context, RoomViewModel roomViewModel, ResourceModel resource) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Offer'),
        content: Text('Are you sure you want to delete your offer of ${resource.item ?? resource.type}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await roomViewModel.deleteResourceOffer(resource);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Offer deleted successfully'),
              backgroundColor: AppTheme.success,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete offer: $e'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    }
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

class _MyRequestsTab extends StatelessWidget {
  const _MyRequestsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<RoomViewModel>(
      builder: (context, roomViewModel, child) {
        if (!roomViewModel.isRoomActive) {
          return _buildEmptyState(
            icon: Icons.chat_bubble_outline,
            title: 'Not in a Room',
            message: 'Join or create a room to manage your requests',
          );
        }

        final myRequests = roomViewModel.myRequestedResources;

        if (myRequests.isEmpty) {
          return _buildEmptyState(
            icon: Icons.help_outline,
            title: 'No Requests Yet',
            message: 'You haven\'t requested any resources yet',
          );
        }

        // Reverse to show newest first
        final reversedRequests = myRequests.reversed.toList();

        return ListView.builder(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          itemCount: reversedRequests.length,
          itemBuilder: (context, index) {
            final resource = reversedRequests[index];
            final offers = roomViewModel.getOffersForRequest(resource.timestamp);
            
            return _MyRequestCardWithOffers(
              resource: resource,
              offers: offers,
              onDelete: () => _deleteRequest(context, roomViewModel, resource),
              onAcceptOffer: (offer) => _acceptOffer(context, roomViewModel, offer, resource),
            );
          },
        );
      },
    );
  }

  Future<void> _acceptOffer(BuildContext context, RoomViewModel roomViewModel, ResourceModel offer, ResourceModel request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accept Offer'),
        content: Text('Accept ${offer.deviceName}\'s offer for ${request.item ?? request.type}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
            child: const Text('Accept'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await roomViewModel.acceptOffer(offer, request);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Offer accepted! A message has been sent to the room.'),
              backgroundColor: AppTheme.success,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to accept offer: $e'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteRequest(BuildContext context, RoomViewModel roomViewModel, ResourceModel resource) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Request'),
        content: Text('Are you sure you want to delete your request for ${resource.item ?? resource.type}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await roomViewModel.deleteResourceRequest(resource);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Request deleted successfully'),
              backgroundColor: AppTheme.success,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete request: $e'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    }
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

class _MyResourceCard extends StatelessWidget {
  final ResourceModel resource;
  final bool isOffer;
  final VoidCallback onDelete;

  const _MyResourceCard({
    required this.resource,
    required this.isOffer,
    required this.onDelete,
  });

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
        return AppTheme.warning;
      case 'food':
        return AppTheme.success;
      default:
        return AppTheme.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor();

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon, item name, and delete button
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
                        'Quantity: ${resource.quantity}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.error),
                  onPressed: onDelete,
                  tooltip: 'Delete',
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spaceMd),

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

            if (resource.description != null && resource.description!.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spaceMd),
              Text(
                resource.description!,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Widget for request card with offers
class _MyRequestCardWithOffers extends StatefulWidget {
  final ResourceModel resource;
  final List<ResourceModel> offers;
  final VoidCallback onDelete;
  final Function(ResourceModel) onAcceptOffer;

  const _MyRequestCardWithOffers({
    required this.resource,
    required this.offers,
    required this.onDelete,
    required this.onAcceptOffer,
  });

  @override
  State<_MyRequestCardWithOffers> createState() => _MyRequestCardWithOffersState();
}

class _MyRequestCardWithOffersState extends State<_MyRequestCardWithOffers> {
  bool _showingOffers = false;

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor();

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceLg),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon, item name, and delete button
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
                      if (widget.resource.item != null && widget.resource.item!.isNotEmpty)
                        Text(
                          widget.resource.item!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'Quantity: ${widget.resource.quantity}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.error),
                  onPressed: widget.onDelete,
                  tooltip: 'Delete',
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spaceMd),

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
                widget.resource.category?.toUpperCase() ?? 'OTHER',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.white,
                ),
              ),
            ),

            if (widget.resource.description != null && widget.resource.description!.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spaceMd),
              Text(
                widget.resource.description!,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                  height: 1.4,
                ),
              ),
            ],

            // Offers section
            if (widget.offers.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spaceMd),
              const Divider(),
              const SizedBox(height: AppTheme.spaceSm),
              
              // Offers header with count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.volunteer_activism, size: 20, color: AppTheme.success),
                      const SizedBox(width: AppTheme.spaceXs),
                      Text(
                        '${widget.offers.length} ${widget.offers.length == 1 ? 'Offer' : 'Offers'}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.success,
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _showingOffers = !_showingOffers),
                    icon: Icon(
                      _showingOffers ? Icons.expand_less : Icons.expand_more,
                      size: 20,
                    ),
                    label: Text(_showingOffers ? 'Hide' : 'Show All'),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.primaryRed),
                  ),
                ],
              ),

              // Show offers when expanded
              if (_showingOffers) ...[
                const SizedBox(height: AppTheme.spaceSm),
                ...widget.offers.map((offer) => _buildOfferCard(offer)),
              ],
            ] else ...[
              const SizedBox(height: AppTheme.spaceMd),
              const Divider(),
              const SizedBox(height: AppTheme.spaceSm),
              Row(
                children: [
                  Icon(Icons.hourglass_empty, size: 18, color: AppTheme.mediumGray),
                  const SizedBox(width: AppTheme.spaceXs),
                  Text(
                    'No offers yet',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.mediumGray,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard(ResourceModel offer) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSm),
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: AppTheme.success.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.success.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          // Offer provider icon
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSm),
            decoration: BoxDecoration(
              color: AppTheme.success,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: AppTheme.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMd),
          
          // Offer details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.deviceName ?? 'Unknown',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (offer.description != null && offer.description!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      offer.description!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Accept button
          ElevatedButton(
            onPressed: () => widget.onAcceptOffer(offer),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success,
              foregroundColor: AppTheme.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: AppTheme.spaceSm,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
            ),
            child: const Text(
              'Accept',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor() {
    switch (widget.resource.category?.toLowerCase()) {
      case 'medical':
        return AppTheme.error;
      case 'food':
        return AppTheme.success;
      case 'shelter':
        return AppTheme.info;
      case 'communication':
        return AppTheme.warning;
      default:
        return AppTheme.mediumGray;
    }
  }

  IconData _getCategoryIcon() {
    switch (widget.resource.category?.toLowerCase()) {
      case 'medical':
        return Icons.medical_services;
      case 'food':
        return Icons.restaurant;
      case 'shelter':
        return Icons.home;
      case 'communication':
        return Icons.phone;
      default:
        return Icons.category;
    }
  }
}
