import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';

/// ViewModel for managing notification state and operations
/// Uses ChangeNotifier for reactive UI updates
class NotificationViewModel extends ChangeNotifier {
  final NotificationRepository _repository = NotificationRepository();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get unread notifications only
  List<NotificationModel> get unreadNotifications {
    return _notifications.where((n) => n.isRead == 0).toList();
  }

  /// Load all notifications
  Future<void> loadNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications = await _repository.getAllNotifications();
      _unreadCount = await _repository.getUnreadCount();
      print('[VM] Loaded ${_notifications.length} notifications, $_unreadCount unread');
    } catch (e) {
      _error = 'Failed to load notifications: $e';
      print('[VM] Error loading notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load only unread notifications
  Future<void> loadUnreadNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications = await _repository.getUnreadNotifications();
      _unreadCount = _notifications.length;
      print('[VM] Loaded ${_notifications.length} unread notifications');
    } catch (e) {
      _error = 'Failed to load unread notifications: $e';
      print('[VM] Error loading unread notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new notification
  Future<void> createNotification(
    String id,
    String title,
    String message,
    NotificationType type,
  ) async {
    try {
      final notification = NotificationModel(
        id: id,
        title: title,
        message: message,
        timestamp: DateTime.now().toIso8601String(),
        type: type.value,
        isRead: 0,
      );

      await _repository.createNotification(notification);
      await loadNotifications();
      print('[VM] Notification created: $id');
    } catch (e) {
      _error = 'Failed to create notification: $e';
      print('[VM] Error creating notification: $e');
    }
  }

  /// Mark a notification as read
  Future<void> markAsRead(String id) async {
    try {
      await _repository.markAsRead(id);
      
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: 1);
        _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;
      }
      
      notifyListeners();
      print('[VM] Notification marked as read: $id');
    } catch (e) {
      _error = 'Failed to mark notification as read: $e';
      print('[VM] Error marking notification as read: $e');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();
      
      _notifications = _notifications.map((n) => n.copyWith(isRead: 1)).toList();
      _unreadCount = 0;
      
      notifyListeners();
      print('[VM] All notifications marked as read');
    } catch (e) {
      _error = 'Failed to mark all notifications as read: $e';
      print('[VM] Error marking all notifications as read: $e');
    }
  }

  /// Delete a notification
  Future<void> deleteNotification(String id) async {
    try {
      await _repository.deleteNotification(id);
      
      final notification = _notifications.firstWhere((n) => n.id == id);
      if (notification.isRead == 0) {
        _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;
      }
      
      _notifications.removeWhere((n) => n.id == id);
      notifyListeners();
      print('[VM] Notification deleted: $id');
    } catch (e) {
      _error = 'Failed to delete notification: $e';
      print('[VM] Error deleting notification: $e');
    }
  }

  /// Delete all notifications
  Future<void> deleteAllNotifications() async {
    try {
      await _repository.deleteAllNotifications();
      _notifications.clear();
      _unreadCount = 0;
      notifyListeners();
      print('[VM] All notifications deleted');
    } catch (e) {
      _error = 'Failed to delete all notifications: $e';
      print('[VM] Error deleting all notifications: $e');
    }
  }

  /// Delete old notifications (older than specified days)
  Future<void> deleteOldNotifications(int daysOld) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
      await _repository.deleteOldNotifications(cutoffDate);
      await loadNotifications();
      print('[VM] Old notifications deleted (older than $daysOld days)');
    } catch (e) {
      _error = 'Failed to delete old notifications: $e';
      print('[VM] Error deleting old notifications: $e');
    }
  }

  /// Get notifications by type
  Future<List<NotificationModel>> getNotificationsByType(NotificationType type) async {
    try {
      return await _repository.getNotificationsByType(type.value);
    } catch (e) {
      print('[VM] Error getting notifications by type: $e');
      return [];
    }
  }

  /// Refresh unread count
  Future<void> refreshUnreadCount() async {
    try {
      _unreadCount = await _repository.getUnreadCount();
      notifyListeners();
      print('[VM] Unread count refreshed: $_unreadCount');
    } catch (e) {
      print('[VM] Error refreshing unread count: $e');
    }
  }
}
