import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';

class RequestResourceScreen extends StatefulWidget {
  final String category;
  
  const RequestResourceScreen({
    super.key,
    required this.category,
  });

  @override
  State<RequestResourceScreen> createState() => _RequestResourceScreenState();
}

class _RequestResourceScreenState extends State<RequestResourceScreen> {
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSubmitting = false;
  String _urgency = 'normal'; // low, normal, high

  @override
  void dispose() {
    _itemController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _requestResource() async {
    if (_itemController.text.trim().isEmpty ||
        _quantityController.text.trim().isEmpty) {
      _showSnackBar('Please fill in all required fields');
      return;
    }

    final roomViewModel = context.read<RoomViewModel>();
    
    // Check if user is in an active room
    if (!roomViewModel.isRoomActive) {
      _showSnackBar('You must be in an active room to request resources');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Send resource request via nearby connections
      await roomViewModel.sendResourceRequest(
        category: widget.category,
        item: _itemController.text.trim(),
        quantity: int.tryParse(_quantityController.text.trim()) ?? 1,
        description: _descriptionController.text.trim(),
        urgency: _urgency,
      );

      if (!mounted) return;
      _showSnackBar('Resource requested successfully!');
      Navigator.pop(context);
    } catch (e) {
      _showSnackBar('Failed to request resource: $e');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.primaryRed,
      ),
    );
  }

  IconData _getCategoryIcon() {
    switch (widget.category.toLowerCase()) {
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

  Color _getUrgencyColor() {
    switch (_urgency) {
      case 'low':
        return AppTheme.success;
      case 'high':
        return AppTheme.error;
      default:
        return AppTheme.warning;
    }
  }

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
        title: Text(
          'Request ${widget.category}',
          style: const TextStyle(
            color: AppTheme.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icon
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppTheme.success.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getCategoryIcon(),
                    size: 50,
                    color: AppTheme.success,
                  ),
                ),
              ),

              const SizedBox(height: AppTheme.spaceXxl),

              // Title
              Text(
                'Request ${widget.category} Resources',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppTheme.spaceMd),

              Text(
                'Request needed resources from others in your room',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppTheme.spaceXxl),

              // Item Name Input
              TextField(
                controller: _itemController,
                decoration: InputDecoration(
                  labelText: 'Item Name *',
                  hintText: 'e.g., First Aid Kit',
                  prefixIcon: const Icon(Icons.label, color: AppTheme.success),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    borderSide: const BorderSide(color: AppTheme.success, width: 2),
                  ),
                ),
                enabled: !_isSubmitting,
              ),

              const SizedBox(height: AppTheme.spaceLg),

              // Quantity Input
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Quantity *',
                  hintText: 'e.g., 5',
                  prefixIcon: const Icon(Icons.numbers, color: AppTheme.success),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    borderSide: const BorderSide(color: AppTheme.success, width: 2),
                  ),
                ),
                enabled: !_isSubmitting,
              ),

              const SizedBox(height: AppTheme.spaceLg),

              // Urgency Selector
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Urgency Level',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  Row(
                    children: [
                      Expanded(
                        child: _UrgencyButton(
                          label: 'Low',
                          color: AppTheme.success,
                          selected: _urgency == 'low',
                          onTap: () => setState(() => _urgency = 'low'),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceSm),
                      Expanded(
                        child: _UrgencyButton(
                          label: 'Normal',
                          color: AppTheme.warning,
                          selected: _urgency == 'normal',
                          onTap: () => setState(() => _urgency = 'normal'),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceSm),
                      Expanded(
                        child: _UrgencyButton(
                          label: 'High',
                          color: AppTheme.error,
                          selected: _urgency == 'high',
                          onTap: () => setState(() => _urgency = 'high'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.spaceLg),

              // Description Input
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Additional details...',
                  prefixIcon: const Icon(Icons.description, color: AppTheme.success),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    borderSide: const BorderSide(color: AppTheme.success, width: 2),
                  ),
                ),
                enabled: !_isSubmitting,
              ),

              const SizedBox(height: AppTheme.spaceXxl),

              // Request Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _requestResource,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.success,
                  foregroundColor: AppTheme.white,
                  padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLg),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.white),
                        ),
                      )
                    : const Text(
                        'Send Request',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),

              const SizedBox(height: AppTheme.spaceLg),

              // Info text
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  border: Border.all(
                    color: AppTheme.success.withOpacity(0.2),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppTheme.success,
                      size: 20,
                    ),
                    SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: Text(
                        'Your request will be broadcast to all participants in the current room. Those who can help will respond.',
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
            ],
          ),
        ),
      ),
    );
  }
}

class _UrgencyButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _UrgencyButton({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMd),
        decoration: BoxDecoration(
          color: selected ? color : AppTheme.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: color,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? AppTheme.white : color,
            fontWeight: selected ? FontWeight.bold : FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
