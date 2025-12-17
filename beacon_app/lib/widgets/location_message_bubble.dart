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
    
    // Try multiple URL schemes in order of preference
    final urls = [
      // 1. Geo URI (works with any maps app)
      Uri.parse('geo:$lat,$lng?q=$lat,$lng'),
      // 2. Google Maps app-specific URL with navigation
      Uri.parse('google.navigation:q=$lat,$lng'),
      // 3. Google Maps HTTPS URL with directions
      Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving'),
      // 4. Google Maps HTTPS URL just showing location
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng'),
      // 5. Simple Google Maps URL
      Uri.parse('https://www.google.com/maps/@$lat,$lng,17z'),
      // 6. OpenStreetMap fallback
      Uri.parse('https://www.openstreetmap.org/?mlat=$lat&mlon=$lng&zoom=17'),
    ];
    
    bool launched = false;
    
    for (final url in urls) {
      try {
        debugPrint('[LocationBubble] Trying URL: $url');
        
        // Use platformDefault for geo URIs, externalApplication for web URLs
        final mode = url.scheme == 'geo' || url.scheme == 'google.navigation'
            ? LaunchMode.externalApplication
            : LaunchMode.externalApplication;
        
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: mode);
          launched = true;
          debugPrint('[LocationBubble] Successfully opened: $url');
          break;
        }
      } catch (e) {
        debugPrint('[LocationBubble] Failed to open $url: $e');
        continue;
      }
    }
    
    if (!launched) {
      // Last resort: try opening in browser with no checks
      try {
        final browserUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
        await launchUrl(browserUrl, mode: LaunchMode.inAppBrowserView);
        launched = true;
      } catch (e) {
        debugPrint('[LocationBubble] Browser fallback also failed: $e');
      }
    }
    
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open maps. Location: $lat, $lng'),
          backgroundColor: AppTheme.error,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Copy',
            textColor: AppTheme.white,
            onPressed: () {
              // This would need clipboard package, just show message for now
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copy the coordinates shown')),
              );
            },
          ),
        ),
      );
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
