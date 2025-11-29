import 'package:flutter/material.dart';

/// Model for notification items
class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  final bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = false,
  });

  NotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    DateTime? timestamp,
    NotificationType? type,
    bool? isRead,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
    );
  }
}

enum NotificationType { emergency, alert, info, device }

extension NotificationTypeExtension on NotificationType {
  IconData get icon {
    switch (this) {
      case NotificationType.emergency:
        return Icons.emergency;
      case NotificationType.alert:
        return Icons.warning_amber_rounded;
      case NotificationType.info:
        return Icons.info_outline;
      case NotificationType.device:
        return Icons.devices;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.emergency:
        return const Color(0xFFF44336); // red
      case NotificationType.alert:
        return const Color(0xFFFF9800); // orange
      case NotificationType.info:
        return const Color(0xFF2196F3); // blue
      case NotificationType.device:
        return const Color(0xFF4CAF50); // green
    }
  }
}
