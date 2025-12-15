import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';
import '../theme/app_theme.dart';
import 'offer_resource_screen.dart';
import 'request_resource_screen.dart';
import 'available_resources_screen.dart';
import 'requested_resources_screen.dart';
import 'my_resources_screen.dart';

enum ResourceCategory { medical, shelter, food }

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  ResourceCategory selected = ResourceCategory.medical; // default open

  // User's requests/offers (Demo data - replace with actual data from backend)
  List<ResourceRequest> _userRequests = [
    ResourceRequest(
      id: '1',
      userId: 'user123',
      type: ResourceType.food,
      itemName: 'Bottled Water',
      quantity: '10 bottles',
      status: RequestStatus.approved,
      requestedAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      isOffer: false,
    ),
    ResourceRequest(
      id: '2',
      userId: 'user123',
      type: ResourceType.shelter,
      itemName: 'Community Center Shelter',
      quantity: '15 beds',
      description: 'Heated space with basic amenities',
      status: RequestStatus.pending,
      requestedAt: DateTime.now().subtract(const Duration(hours: 5)),
      isOffer: true, // Offering shelter space
    ),
    ResourceRequest(
      id: '3',
      userId: 'user123',
      type: ResourceType.medical,
      itemName: 'First Aid Kit',
      quantity: '1',
      status: RequestStatus.fulfilled,
      requestedAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
      isOffer: true,
    ),
    ResourceRequest(
      id: '4',
      userId: 'user123',
      type: ResourceType.food,
      itemName: 'Canned Food',
      quantity: '5 cans',
      status: RequestStatus.rejected,
      requestedAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      isOffer: false,
      notes: 'Currently out of stock',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _lastUpdate = DateTime.now();
    
    // Initialize state manager with demo data
    _stateManager.initializeRequests(_userRequests);
    
    // Listen to request updates from state manager
    _requestsSubscription = _stateManager.requestsStream.listen((requests) {
      if (mounted) {
        setState(() {
          _userRequests = requests;
          _lastUpdate = DateTime.now();
        });
      }
    });
    
    // Start auto-refresh timer (every 5 seconds)
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _requestsSubscription?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _fetchNewRequests();
    });
  }

  // Simulates fetching new requests from backend
  void _fetchNewRequests() async {
    // TODO: Replace with actual API call
    // Example: final newRequests = await api.fetchUserRequests();
    
    // Simulate random new request (demo purpose)
    if (DateTime.now().second % 15 == 0) {
      final newRequest = ResourceRequest(
        id: 'new_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'user123',
        type: [ResourceType.medical, ResourceType.food, ResourceType.shelter][
            DateTime.now().second % 3],
        itemName: ['Emergency Supplies', 'Water Bottles', 'Medical Kit', 'Shelter Beds'][
            DateTime.now().second % 4],
        quantity: '${DateTime.now().second % 10 + 1}',
        status: RequestStatus.pending,
        requestedAt: DateTime.now(),
        isOffer: DateTime.now().second % 2 == 0,
      );
      
      // Add through state manager so all listeners are notified
      _stateManager.addRequest(newRequest);
      
      setState(() {
        _lastUpdate = DateTime.now();
      });
      
      // Show snackbar notification
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.new_releases, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('New request update received!'),
              ],
            ),
            backgroundColor: const Color(0xFF3CCB7F),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Manual refresh triggered by user
  Future<void> _manualRefresh() async {
    // TODO: Replace with actual API call
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _lastUpdate = DateTime.now();
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Requests updated'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppTheme.primaryRed,
        title: const Text(
          'Resource Sharing',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.white,
          ),
        ),
      ),

      body: SafeArea(
        child: Center(
          // Constrain width on web so it looks like the mobile mock
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: RefreshIndicator(
              onRefresh: _manualRefresh,
              color: const Color(0xFF3CCB7F),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Toggle between resources and my requests
                    Row(
                      children: [
                        Expanded(
                          child: _TabButton(
                            label: 'Available Resources',
                            selected: !_showMyRequests,
                            onTap: () => setState(() => _showMyRequests = false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TabButton(
                            label: 'My Requests',
                            selected: _showMyRequests,
                            onTap: () => setState(() => _showMyRequests = true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Last update indicator
                    if (_showMyRequests && _lastUpdate != null)
                      Center(
                        child: Text(
                          'Auto-updating every 5s • Last: ${_formatUpdateTime(_lastUpdate!)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black45,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),

                    // Show either resources or user requests
                    if (!_showMyRequests) ..._buildResourcesView(theme),
                    if (_showMyRequests) ..._buildMyRequestsView(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }

  // Build resources view
  List<Widget> _buildResourcesView(ThemeData theme) {
    return [
      // Category buttons
      Row(
        children: [
          Expanded(
            child: _CategoryButton(
              icon: Icons.monitor_heart,
              label: 'Medical',
              selected: selected == ResourceCategory.medical,
              onTap: () =>
                  setState(() => selected = ResourceCategory.medical),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: _CategoryButton(
              icon: Icons.house_rounded,
              label: 'Shelter',
              selected: selected == ResourceCategory.shelter,
              onTap: () =>
                  setState(() => selected = ResourceCategory.shelter),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: _CategoryButton(
              icon: Icons.restaurant,
              label: 'Food',
              selected: selected == ResourceCategory.food,
              onTap: () =>
                  setState(() => selected = ResourceCategory.food),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),

      // Table for selected category
      if (selected != null) _buildTable(theme),
      const SizedBox(height: 18),

      // Request/Offer buttons for selected category
      if (selected != null)
        // Shelter: Only offer (people offer shelter, others request it)
        // Medical/Food: Both request and offer
        selected == ResourceCategory.shelter
            ? SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showOfferDialog(
                    _categoryToResourceType(selected!),
                    null,
                  ),
                  icon: const Icon(Icons.volunteer_activism),
                  label: const Text('Offer Shelter Space'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF884A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              )
            : Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showRequestDialog(
                        _categoryToResourceType(selected!),
                        null,
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Request Resource'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF34C759),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Category-specific quick action cards
                  if (selected == ResourceCategory.medical)
                    _QuickActionCard(
                      icon: Icons.monitor_heart,
                      label: 'Medical Supplies',
                      description: 'Request or offer medical supplies',
                      category: 'medical',
                    ),
                  if (selected == ResourceCategory.shelter)
                    _QuickActionCard(
                      icon: Icons.house_rounded,
                      label: 'Shelter Space',
                      description: 'Request or offer shelter space',
                      category: 'shelter',
                    ),
                  if (selected == ResourceCategory.food)
                    _QuickActionCard(
                      icon: Icons.restaurant,
                      label: 'Food & Water',
                      description: 'Request or offer food and water',
                      category: 'food',
                    ),
                  const SizedBox(height: 18),

                  // View Resources Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AvailableResourcesScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.info,
                            foregroundColor: AppTheme.white,
                            padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMd),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            ),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.inventory_2, size: 20),
                          label: const Text(
                            'Available',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceMd),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RequestedResourcesScreen(),
                              ),
                            );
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
                          icon: const Icon(Icons.help_outline, size: 20),
                          label: const Text(
                            'Requests',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppTheme.spaceMd),

                  // My Resources Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MyResourcesScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryRed,
                        foregroundColor: AppTheme.white,
                        padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMd),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        ),
                        elevation: 2,
                      ),
                      icon: const Icon(Icons.person, size: 20),
                      label: const Text(
                        'My Resources',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Info text
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spaceMd),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      border: Border.all(
                        color: AppTheme.primaryRed.withOpacity(0.2),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppTheme.primaryRed,
                          size: 20,
                        ),
                        SizedBox(width: AppTheme.spaceMd),
                        Expanded(
                          child: Text(
                            'Join an active room to share resources with nearby participants.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
      const SizedBox(height: 8),
      Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.notifications_active, size: 16, color: Colors.black38),
            SizedBox(width: 6),
            Text(
              'You\'ll receive notifications for status updates',
              style: TextStyle(fontSize: 12, color: Colors.black38),
            ),
          ],
        ),
      ),
    ];
  }

  ResourceType _categoryToResourceType(ResourceCategory category) {
    switch (category) {
      case ResourceCategory.medical:
        return ResourceType.medical;
      case ResourceCategory.shelter:
        return ResourceType.shelter;
      case ResourceCategory.food:
        return ResourceType.food;
    }
  }

  // Get available items for the selected category
  List<String> _getAvailableItems(ResourceType type) {
    switch (type) {
      case ResourceType.medical:
        return _medical.map((row) => row[0]).toList();
      case ResourceType.shelter:
        return _shelter.map((row) => row[0]).toList();
      case ResourceType.food:
        return _food.map((row) => row[0]).toList();
    }
  }

  void _showRequestDialog(ResourceType type, String? prefilledItem) {
    final quantityController = TextEditingController();
    final descriptionController = TextEditingController();
    String? selectedItem = prefilledItem;
    final availableItems = _getAvailableItems(type);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(type.icon, color: const Color(0xFF34C759)),
              const SizedBox(width: 8),
              Text('Request ${type.displayName}'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedItem,
                  decoration: const InputDecoration(
                    labelText: 'Item Name *',
                    border: OutlineInputBorder(),
                    hintText: 'Select an item',
                  ),
                  items: availableItems.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedItem = value;
                    });
                  },
                  validator: (value) => value == null ? 'Please select an item' : null,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: quantityController,
                  decoration: const InputDecoration(
                    labelText: 'Quantity *',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., 5, 10 bottles, 2 kits',
                  ),
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Additional Details (Optional)',
                    border: OutlineInputBorder(),
                    hintText: 'Urgency, special needs, etc.',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                const Text(
                  '* Required fields',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Validate required fields
                if (selectedItem == null || selectedItem!.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please select an item'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                if (quantityController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter quantity'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                // Create new request
                final newRequest = ResourceRequest(
                  id: 'req_${DateTime.now().millisecondsSinceEpoch}',
                  userId: 'user123',
                  type: type,
                  itemName: selectedItem!,
                  quantity: quantityController.text,
                  description: descriptionController.text.isNotEmpty 
                      ? descriptionController.text 
                      : null,
                  status: RequestStatus.pending,
                  requestedAt: DateTime.now(),
                  isOffer: false,
                );
                
                // Add to state manager (this will update all listeners including My Requests tab)
                _stateManager.addRequest(newRequest);
                
                // TODO: Also submit to backend
                // await api.submitRequest(newRequest);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Request submitted for $selectedItem. '
                      'Providers will review and you\'ll be notified of their decision.',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.pop(context);
                
                // Auto-switch to My Requests tab to show the new request
                setState(() {
                  _showMyRequests = true;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF34C759),
                foregroundColor: Colors.white,
              ),
              child: const Text('Submit Request'),
            ),
          ],
        ),
      ),
    );
  }

  void _showOfferDialog(ResourceType type, String? prefilledItem) {
    final itemController = TextEditingController(text: prefilledItem);
    final quantityController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(type.icon, color: const Color(0xFFFF884A)),
            const SizedBox(width: 8),
            Text('Offer ${type.displayName}'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: itemController,
                decoration: const InputDecoration(
                  labelText: 'Item Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity Available',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Additional Details (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (itemController.text.isNotEmpty) {
                // Create new offer
                final newOffer = ResourceRequest(
                  id: 'offer_${DateTime.now().millisecondsSinceEpoch}',
                  userId: 'user123',
                  type: type,
                  itemName: itemController.text,
                  quantity: quantityController.text.isNotEmpty 
                      ? quantityController.text 
                      : null,
                  description: descriptionController.text.isNotEmpty 
                      ? descriptionController.text 
                      : null,
                  status: RequestStatus.pending,
                  requestedAt: DateTime.now(),
                  isOffer: true,
                );
                
                // Add to state manager (this will update all listeners including My Requests tab)
                _stateManager.addRequest(newOffer);
                
                // TODO: Also submit to backend
                // await api.submitOffer(newOffer);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Offer submitted for ${itemController.text}. '
                      'You\'ll receive requests and can approve/reject them.',
                    ),
                    backgroundColor: const Color(0xFFFF884A),
                  ),
                );
                Navigator.pop(context);
                
                // Auto-switch to My Requests tab to show the new offer
                setState(() {
                  _showMyRequests = true;
                });
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF884A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Offer'),
          ),
        ],
      ),
    );
  }
}

/* --------------------------- UI pieces --------------------------- */

class _CategoryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? AppTheme.primaryRed.withOpacity(0.1) : AppTheme.white;
    final border = selected ? AppTheme.primaryRed : AppTheme.lightGray;
    final iconColor = selected ? AppTheme.primaryRed : AppTheme.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: Ink(
        height: 70,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                color: selected ? AppTheme.primaryRed : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final String category;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: AppTheme.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  child: Icon(
                    icon,
                    size: 32,
                    color: AppTheme.primaryRed,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RequestResourceScreen(category: category),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      foregroundColor: AppTheme.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMd),
                      elevation: 0,
                    ),
                    child: const Text('Request', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OfferResourceScreen(category: category),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.warning,
                      foregroundColor: AppTheme.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMd),
                      elevation: 0,
                    ),
                    child: const Text('Offer', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final ResourceRequest request;

  const _RequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: request.status.color.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: request.type.icon == Icons.medical_services
                        ? const Color(0xFFF1F4FF)
                        : request.type.icon == Icons.house_rounded
                            ? const Color(0xFFFFF4E6)
                            : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(request.type.icon, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.itemName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (request.quantity != null)
                        Text(
                          request.quantity!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: request.status.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(request.status.icon, size: 16, color: request.status.color),
                      const SizedBox(width: 4),
                      Text(
                        request.status.displayName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: request.status.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  request.isOffer ? Icons.volunteer_activism : Icons.help_outline,
                  size: 14,
                  color: Colors.black45,
                ),
                const SizedBox(width: 4),
                Text(
                  request.actionText,
                  style: const TextStyle(fontSize: 12, color: Colors.black45),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.access_time, size: 14, color: Colors.black45),
                const SizedBox(width: 4),
                Text(
                  _formatTimestamp(request.requestedAt),
                  style: const TextStyle(fontSize: 12, color: Colors.black45),
                ),
              ],
            ),
            if (request.description != null) ...[
              const SizedBox(height: 8),
              Text(
                request.description!,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
            if (request.notes != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 14, color: Colors.black54),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        request.notes!,
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }
}
