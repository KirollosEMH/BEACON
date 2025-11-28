import '../dao/notification_dao.dart';
import '../models/notification_model.dart';

/// Repository for notification data operations
/// Provides abstraction layer between ViewModels and DAOs
class NotificationRepository {
  final NotificationDao _notificationDao = NotificationDao();

  /// Create a new notification
  Future<int> createNotification(NotificationModel notification) async {
    return await _notificationDao.insertNotification(notification);
  }

  /// Get all notifications
  Future<List<NotificationModel>> getAllNotifications() async {
    return await _notificationDao.getAllNotifications();
  }

  /// Get unread notifications
  Future<List<NotificationModel>> getUnreadNotifications() async {
    return await _notificationDao.getUnreadNotifications();
  }

  /// Get notifications by type
  Future<List<NotificationModel>> getNotificationsByType(String type) async {
    return await _notificationDao.getNotificationsByType(type);
  }

  /// Get a specific notification
  Future<NotificationModel?> getNotification(String id) async {
    return await _notificationDao.getNotification(id);
  }

  /// Mark notification as read
  Future<int> markAsRead(String id) async {
    return await _notificationDao.markAsRead(id);
  }

  /// Mark all notifications as read
  Future<int> markAllAsRead() async {
    return await _notificationDao.markAllAsRead();
  }

  /// Update notification
  Future<int> updateNotification(NotificationModel notification) async {
    return await _notificationDao.updateNotification(notification);
  }

  /// Delete a notification
  Future<int> deleteNotification(String id) async {
    return await _notificationDao.deleteNotification(id);
  }

  /// Delete all notifications
  Future<int> deleteAllNotifications() async {
    return await _notificationDao.deleteAllNotifications();
  }

  /// Delete old notifications
  Future<int> deleteOldNotifications(DateTime before) async {
    return await _notificationDao.deleteOldNotifications(before.toIso8601String());
  }

  /// Get unread count
  Future<int> getUnreadCount() async {
    return await _notificationDao.getUnreadCount();
  }

  /// Get count by type
  Future<int> getCountByType(String type) async {
    return await _notificationDao.getCountByType(type);
  }
}
