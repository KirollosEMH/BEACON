import 'package:flutter/material.dart';

/// Database model for notifications
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String timestamp;
  final String type;
  final int isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = 0,
  });

  /// Convert model to map for database insertion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'timestamp': timestamp,
      'type': type,
      'isRead': isRead,
    };
  }

  /// Create model from database map
  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as String,
      title: map['title'] as String,
      message: map['message'] as String,
      timestamp: map['timestamp'] as String,
      type: map['type'] as String,
      isRead: map['isRead'] as int,
    );
  }

  /// Create a copy with updated fields
  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    String? timestamp,
    String? type,
    int? isRead,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
    );
  }

  /// Get notification type enum from string
  NotificationType get notificationType {
    switch (type) {
      case 'emergency':
        return NotificationType.emergency;
      case 'alert':
        return NotificationType.alert;
      case 'info':
        return NotificationType.info;
      case 'device':
        return NotificationType.device;
      default:
        return NotificationType.info;
    }
  }

  /// Get DateTime from timestamp string
  DateTime get dateTime {
    return DateTime.parse(timestamp);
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
        return const Color(0xFFF44336);
      case NotificationType.alert:
        return const Color(0xFFFF9800);
      case NotificationType.info:
        return const Color(0xFF2196F3);
      case NotificationType.device:
        return const Color(0xFF4CAF50);
    }
  }

  String get value {
    return toString().split('.').last;
  }
}
