import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';
import '../database/viewmodels/resource_viewmodel.dart';
import '../database/models/resource_model.dart';

enum ResourceCategory { medical, shelter, food }

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  ResourceCategory? selected = ResourceCategory.medical;
  bool _showMyRequests = false;
  final _viewModel = ResourceViewModel();
  
  // For demo purposes - in production, get from auth/session
  final int _currentUserId = 1;

  @override
  void initState() {
    super.initState();
    _loadResources();
    
    // Listen to viewmodel changes
    _viewModel.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _loadResources() async {
    await _viewModel.loadUserResources(_currentUserId);
  }

  Future<void> _manualRefresh() async {
    await _loadResources();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resources refreshed'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FB),
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: const Color(0xFFF0FAF6),
        title: const Text(
          'Resource Sharing Coordination',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: RefreshIndicator(
              onRefresh: _manualRefresh,
              color: const Color(0xFF3CCB7F),
              child: _viewModel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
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
                                  label: 'Offered Resources',
                                  selected: _showMyRequests,
                                  onTap: () => setState(() => _showMyRequests = true),
                                ),
                              ),
                            ],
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

  // Build resources view (available resources - will be from P2P in future)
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
              onTap: () => setState(() => selected = ResourceCategory.medical),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: _CategoryButton(
              icon: Icons.house_rounded,
              label: 'Shelter',
              selected: selected == ResourceCategory.shelter,
              onTap: () => setState(() => selected = ResourceCategory.shelter),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: _CategoryButton(
              icon: Icons.restaurant,
              label: 'Food',
              selected: selected == ResourceCategory.food,
              onTap: () => setState(() => selected = ResourceCategory.food),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),

      // Info message about P2P
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Row(
          children: const [
            Icon(Icons.info_outline, size: 20, color: Colors.blue),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Available resources will be fetched from P2P network (in development)',
                style: TextStyle(fontSize: 13, color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),

      // Request/Offer buttons for selected category
      if (selected != null)
        selected == ResourceCategory.shelter
            ? SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showOfferDialog(
                    _categoryToResourceType(selected!),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showOfferDialog(
                        _categoryToResourceType(selected!),
                      ),
                      icon: const Icon(Icons.volunteer_activism),
                      label: const Text('Offer Resource'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF884A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      const SizedBox(height: 18)

      // Info hint
      // Center(
      //   child: Row(
      //     mainAxisSize: MainAxisSize.min,
      //     children: const [
      //       Icon(Icons.info_outline, size: 16, color: Colors.black38),
      //       SizedBox(width: 6),
      //       Flexible(
      //         child: Text(
      //           'Requests are approved by resource providers or coordinators',
      //           style: TextStyle(fontSize: 12, color: Colors.black38),
      //           textAlign: TextAlign.center,
      //         ),
      //       ),
      //     ],
      //   ),
      // ),
    ];
  }

  // Build my requests view
  List<Widget> _buildMyRequestsView() {
    final userRequests = _viewModel.resources;

    if (userRequests.isEmpty) {
      return [
        const SizedBox(height: 60),
        Center(
          child: Column(
            children: const [
              Icon(Icons.inbox_outlined, size: 64, color: Colors.black26),
              SizedBox(height: 16),
              Text(
                'No requests yet',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              SizedBox(height: 8),
              Text(
                'Your requests and offers will appear here',
                style: TextStyle(fontSize: 12, color: Colors.black38),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ];
    }

    return [
      // Request count badge
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.list_alt, size: 16, color: Color(0xFF2E7D32)),
            const SizedBox(width: 6),
            Text(
              '${userRequests.length} ${userRequests.length == 1 ? 'request' : 'requests'}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2E7D32),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      ...userRequests.map((request) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _RequestCard(request: request),
        );
      }),
    ];
  }

  String _categoryToResourceType(ResourceCategory category) {
    switch (category) {
      case ResourceCategory.medical:
        return 'medical';
      case ResourceCategory.shelter:
        return 'shelter';
      case ResourceCategory.food:
        return 'food';
    }
  }

  void _showRequestDialog(String type) {
    final itemController = TextEditingController();
    final quantityController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(_getIconForType(type), color: const Color(0xFF34C759)),
            const SizedBox(width: 8),
            Text('Request ${_capitalize(type)}'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: itemController,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., First Aid Kit, Water',
                ),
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
            onPressed: () async {
              if (itemController.text.isEmpty || quantityController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill in all required fields'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              final id = await _viewModel.requestResource(
                userId: _currentUserId,
                type: type,
                itemName: itemController.text,
                quantity: quantityController.text,
                description: descriptionController.text.isNotEmpty 
                    ? descriptionController.text 
                    : null,
              );

              if (id != null && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Request submitted for ${itemController.text}',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.pop(context);
                
                // Auto-switch to My Requests tab
                setState(() {
                  _showMyRequests = true;
                });
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF34C759),
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }

  void _showOfferDialog(String type) {
    final itemController = TextEditingController();
    final quantityController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(_getIconForType(type), color: const Color(0xFFFF884A)),
            const SizedBox(width: 8),
            Text('Offer ${_capitalize(type)}'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: itemController,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., Bandages, Shelter Beds',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity Available *',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., 10, 5 boxes',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Additional Details (Optional)',
                  border: OutlineInputBorder(),
                  hintText: 'Location, conditions, etc.',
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
            onPressed: () async {
              if (itemController.text.isEmpty || quantityController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill in all required fields'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              final id = await _viewModel.offerResource(
                userId: _currentUserId,
                type: type,
                itemName: itemController.text,
                quantity: quantityController.text,
                description: descriptionController.text.isNotEmpty 
                    ? descriptionController.text 
                    : null,
              );

              if (id != null && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Offer submitted for ${itemController.text}',
                    ),
                    backgroundColor: const Color(0xFFFF884A),
                  ),
                );
                Navigator.pop(context);
                
                // Auto-switch to My Requests tab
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

  IconData _getIconForType(String type) {
    switch (type) {
      case 'medical':
        return Icons.medical_services;
      case 'shelter':
        return Icons.house_rounded;
      case 'food':
        return Icons.restaurant;
      default:
        return Icons.help;
    }
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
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
    final bg = selected ? const Color(0xFFEBF7F1) : Colors.white;
    final border = selected ? const Color(0xFF3CCB7F) : const Color(0x11000000);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        height: 70,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.black87),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF3CCB7F) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFF3CCB7F) : const Color(0x11000000),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final ResourceModel request;

  const _RequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getStatusColor(request.status).withOpacity(0.3),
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
                    color: _getTypeBackgroundColor(request.type),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(_getTypeIcon(request.type), size: 20),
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
                    color: _getStatusColor(request.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_getStatusIcon(request.status), 
                           size: 16, 
                           color: _getStatusColor(request.status)),
                      const SizedBox(width: 4),
                      Text(
                        _capitalize(request.status),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(request.status),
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
                  _formatTimestamp(request.timestamp),
                  style: const TextStyle(fontSize: 12, color: Colors.black45),
                ),
              ],
            ),
            if (request.description != null && request.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                request.description!,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
            if (request.notes != null && request.notes!.isNotEmpty) ...[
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.blue;
      case 'fulfilled':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.access_time;
      case 'approved':
        return Icons.check_circle_outline;
      case 'fulfilled':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'medical':
        return Icons.medical_services;
      case 'shelter':
        return Icons.house_rounded;
      case 'food':
        return Icons.restaurant;
      default:
        return Icons.help;
    }
  }

  Color _getTypeBackgroundColor(String type) {
    switch (type) {
      case 'medical':
        return const Color(0xFFF1F4FF);
      case 'shelter':
        return const Color(0xFFFFF4E6);
      case 'food':
        return const Color(0xFFE8F5E9);
      default:
        return Colors.grey[100]!;
    }
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      final now = DateTime.now();
      final diff = now.difference(dateTime);

      if (diff.inMinutes < 60) {
        return '${diff.inMinutes}m ago';
      } else if (diff.inHours < 24) {
        return '${diff.inHours}h ago';
      } else {
        return '${diff.inDays}d ago';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
