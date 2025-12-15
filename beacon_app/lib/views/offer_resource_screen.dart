import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';
import '../database/models/resource_model.dart';

class OfferResourceScreen extends StatefulWidget {
  final String category;
  
  const OfferResourceScreen({
    super.key,
    required this.category,
  });

  @override
  State<OfferResourceScreen> createState() => _OfferResourceScreenState();
}

class _OfferResourceScreenState extends State<OfferResourceScreen> {
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _itemController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _offerResource() async {
    if (_itemController.text.trim().isEmpty ||
        _quantityController.text.trim().isEmpty) {
      _showSnackBar('Please fill in all required fields');
      return;
    }

    final roomViewModel = context.read<RoomViewModel>();
    
    // Check if user is in an active room
    if (!roomViewModel.isRoomActive) {
      _showSnackBar('You must be in an active room to offer resources');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Send resource offer via nearby connections
      await roomViewModel.sendResourceOffer(
        category: widget.category,
        item: _itemController.text.trim(),
        quantity: int.tryParse(_quantityController.text.trim()) ?? 1,
        description: _descriptionController.text.trim(),
      );

      if (!mounted) return;
      _showSnackBar('Resource offered successfully!');
      Navigator.pop(context);
    } catch (e) {
      _showSnackBar('Failed to offer resource: $e');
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
          'Offer ${widget.category}',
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
                    color: AppTheme.primaryRed.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getCategoryIcon(),
                    size: 50,
                    color: AppTheme.primaryRed,
                  ),
                ),
              ),

              const SizedBox(height: AppTheme.spaceXxl),

              // Title
              Text(
                'Share ${widget.category} Resources',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppTheme.spaceMd),

              Text(
                'Offer resources to others in your room',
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
                  prefixIcon: const Icon(Icons.label, color: AppTheme.primaryRed),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    borderSide: const BorderSide(color: AppTheme.primaryRed, width: 2),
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
                  prefixIcon: const Icon(Icons.numbers, color: AppTheme.primaryRed),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    borderSide: const BorderSide(color: AppTheme.primaryRed, width: 2),
                  ),
                ),
                enabled: !_isSubmitting,
              ),

              const SizedBox(height: AppTheme.spaceLg),

              // Description Input
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Additional details...',
                  prefixIcon: const Icon(Icons.description, color: AppTheme.primaryRed),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    borderSide: const BorderSide(color: AppTheme.primaryRed, width: 2),
                  ),
                ),
                enabled: !_isSubmitting,
              ),

              const SizedBox(height: AppTheme.spaceXxl),

              // Offer Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _offerResource,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryRed,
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
                        'Offer Resource',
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
                        'Your offer will be shared with all participants in the current room. Others can request it directly.',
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
