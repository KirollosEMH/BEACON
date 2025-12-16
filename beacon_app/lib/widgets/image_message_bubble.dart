import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import '../theme/app_theme.dart';
import '../database/viewmodels/room_viewmodel.dart';

/// Widget to display an image message bubble
class ImageMessageBubble extends StatelessWidget {
  final ChatMessage message;
  
  const ImageMessageBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isSent = message.isSent;
    
    return GestureDetector(
      onTap: () => _openFullScreen(context),
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 250,
          maxHeight: 300,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isSent ? 16 : 4),
            bottomRight: Radius.circular(isSent ? 4 : 16),
          ),
          border: Border.all(
            color: isSent ? AppTheme.primaryRed : AppTheme.lightGray,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isSent ? 14 : 2),
            bottomRight: Radius.circular(isSent ? 2 : 14),
          ),
          child: Stack(
            children: [
              // Image
              _buildImage(),
              
              // Overlay with icon
              Positioned(
                right: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(
                    Icons.fullscreen,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (message.imagePath != null) {
      return Image.file(
        File(message.imagePath!),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorWidget();
        },
      );
    } else if (message.imageData != null) {
      return Image.memory(
        message.imageData!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorWidget();
        },
      );
    } else {
      return _buildErrorWidget();
    }
  }

  Widget _buildErrorWidget() {
    return Container(
      width: 200,
      height: 150,
      color: AppTheme.veryLightGray,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.broken_image, size: 48, color: AppTheme.mediumGray),
          SizedBox(height: 8),
          Text(
            'Image not available',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  void _openFullScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FullScreenImageViewer(message: message),
      ),
    );
  }
}

/// Full screen image viewer with save and share options
class FullScreenImageViewer extends StatefulWidget {
  final ChatMessage message;

  const FullScreenImageViewer({
    super.key,
    required this.message,
  });

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  bool _isSaving = false;
  bool _isSharing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          'From ${widget.message.senderName}',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          // Save button
          IconButton(
            onPressed: _isSaving ? null : _saveImage,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : const Icon(Icons.save_alt),
            tooltip: 'Save image',
          ),
          // Share button
          IconButton(
            onPressed: _isSharing ? null : _shareImage,
            icon: _isSharing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : const Icon(Icons.share),
            tooltip: 'Share image',
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: _buildImage(),
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (widget.message.imagePath != null) {
      return Image.file(
        File(widget.message.imagePath!),
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorWidget();
        },
      );
    } else if (widget.message.imageData != null) {
      return Image.memory(
        widget.message.imageData!,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorWidget();
        },
      );
    } else {
      return _buildErrorWidget();
    }
  }

  Widget _buildErrorWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.broken_image, size: 64, color: Colors.white54),
        SizedBox(height: 16),
        Text(
          'Image not available',
          style: TextStyle(color: Colors.white54, fontSize: 16),
        ),
      ],
    );
  }

  Future<void> _saveImage() async {
    setState(() => _isSaving = true);
    
    try {
      String? filePath;
      
      // Get or create file path
      if (widget.message.imagePath != null) {
        filePath = widget.message.imagePath;
      } else if (widget.message.imageData != null) {
        // Save to temp file first
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        filePath = '${tempDir.path}/BEACON_$timestamp.jpg';
        await File(filePath).writeAsBytes(widget.message.imageData!);
      }
      
      if (filePath == null) {
        _showSnackBar('Could not load image data', isError: true);
        return;
      }
      
      // Check for gallery access permission
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: true);
        if (!granted) {
          _showSnackBar('Gallery permission denied', isError: true);
          return;
        }
      }
      
      // Save to gallery
      await Gal.putImage(filePath, album: 'BEACON');
      
      _showSnackBar('Image saved to gallery', isError: false);
    } catch (e) {
      debugPrint('[ImageViewer] Error saving image: $e');
      _showSnackBar('Failed to save image', isError: true);
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _shareImage() async {
    setState(() => _isSharing = true);
    
    try {
      String? filePath;
      
      // Get or create file to share
      if (widget.message.imagePath != null) {
        filePath = widget.message.imagePath;
      } else if (widget.message.imageData != null) {
        // Save to temp file for sharing
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        filePath = '${tempDir.path}/share_${timestamp}.jpg';
        await File(filePath).writeAsBytes(widget.message.imageData!);
      }
      
      if (filePath == null) {
        _showSnackBar('Could not load image data', isError: true);
        return;
      }
      
      // Share the image
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Shared from BEACON',
      );
    } catch (e) {
      debugPrint('[ImageViewer] Error sharing image: $e');
      _showSnackBar('Failed to share image', isError: true);
    } finally {
      setState(() => _isSharing = false);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.error : AppTheme.success,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
