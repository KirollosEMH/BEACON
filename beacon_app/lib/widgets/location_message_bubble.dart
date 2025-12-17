import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';

/// Widget to display a location message bubble with Google Maps preview
class LocationMessageBubble extends StatelessWidget {
  final ChatMessage message;
  
  const LocationMessageBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isSent = message.isSent;
    final lat = message.latitude ?? 0;
    final lng = message.longitude ?? 0;
    final accuracy = message.locationAccuracy ?? 0;
    
    return GestureDetector(
      onTap: () => _openInGoogleMaps(context),
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 280,
        ),
        decoration: BoxDecoration(
          color: isSent ? AppTheme.primaryRed : AppTheme.veryLightGray,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isSent ? 16 : 4),
            bottomRight: Radius.circular(isSent ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Map preview area
            Container(
              height: 140,
              decoration: BoxDecoration(
                color: isSent 
                    ? AppTheme.white.withOpacity(0.2) 
                    : AppTheme.primaryRed.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Static map background (simplified pattern)
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      topRight: Radius.circular(14),
                    ),
                    child: CustomPaint(
                      painter: _MapPatternPainter(
                        lineColor: isSent 
                            ? AppTheme.white.withOpacity(0.3)
                            : AppTheme.primaryRed.withOpacity(0.2),
                      ),
                    ),
                  ),
                  // Center pin
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSent ? AppTheme.white : AppTheme.primaryRed,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.location_on,
                            color: isSent ? AppTheme.primaryRed : AppTheme.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Tap to open in Maps',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Location info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.my_location,
                        size: 16,
                        color: isSent ? AppTheme.white : AppTheme.primaryRed,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Location Shared',
                          style: TextStyle(
                            color: isSent ? AppTheme.white : AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.open_in_new,
                        size: 14,
                        color: isSent ? AppTheme.white.withOpacity(0.7) : AppTheme.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}',
                    style: TextStyle(
                      color: isSent ? AppTheme.white.withOpacity(0.8) : AppTheme.textSecondary,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                  if (accuracy > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '± ${accuracy.toStringAsFixed(0)}m accuracy',
                        style: TextStyle(
                          color: isSent ? AppTheme.white.withOpacity(0.6) : AppTheme.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openInGoogleMaps(BuildContext context) async {
    final lat = message.latitude ?? 0;
    final lng = message.longitude ?? 0;
    
    // Google Maps URL with destination
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving'
    );
    
    // Alternative: Just show the location
    final googleMapsShowUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng'
    );
    
    try {
      // Try navigation URL first
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(googleMapsShowUrl)) {
        await launchUrl(googleMapsShowUrl, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open Google Maps'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('[LocationBubble] Error opening maps: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to open maps'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }
}

/// Custom painter for map-like grid pattern
class _MapPatternPainter extends CustomPainter {
  final Color lineColor;
  
  _MapPatternPainter({required this.lineColor});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    
    // Draw grid lines
    const spacing = 20.0;
    
    // Vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    
    // Horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    
    // Draw some "street" like lines
    final streetPaint = Paint()
      ..color = lineColor.withOpacity(0.5)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
    
    // Main roads
    canvas.drawLine(
      Offset(0, size.height * 0.4),
      Offset(size.width, size.height * 0.4),
      streetPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.5, size.height),
      streetPaint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
