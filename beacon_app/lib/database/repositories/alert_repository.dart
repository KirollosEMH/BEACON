import '../dao/alert_dao.dart';
import '../models/alert_model.dart';

/// Repository for alert operations
/// Provides business logic layer between ViewModels and DAO
class AlertRepository {
  final AlertDao _alertDao = AlertDao();

  /// Create a new alert
  Future<int> createAlert(AlertModel alert) async {
    return await _alertDao.insertAlert(alert);
  }

  /// Get all alerts
  Future<List<AlertModel>> getAllAlerts() async {
    return await _alertDao.getAlerts();
  }

  /// Get alerts by type
  Future<List<AlertModel>> getAlertsByType(String alertType) async {
    return await _alertDao.getAlertsByType(alertType);
  }

  /// Get critical alerts
  Future<List<AlertModel>> getCriticalAlerts() async {
    return await _alertDao.getCriticalAlerts();
  }

  /// Get high priority alerts
  Future<List<AlertModel>> getHighPriorityAlerts() async {
    return await _alertDao.getHighPriorityAlerts();
  }

  /// Get alerts by minimum priority
  Future<List<AlertModel>> getAlertsByPriority(int minPriority) async {
    return await _alertDao.getAlertsByPriority(minPriority);
  }

  /// Get alerts from a specific sender
  Future<List<AlertModel>> getAlertsFromSender(String senderDeviceId) async {
    return await _alertDao.getAlertsFromSender(senderDeviceId);
  }

  /// Get recent alerts
  Future<List<AlertModel>> getRecentAlerts(int limit) async {
    return await _alertDao.getRecentAlerts(limit);
  }

  /// Get a specific alert
  Future<AlertModel?> getAlert(int id) async {
    return await _alertDao.getAlert(id);
  }

  /// Update an alert
  Future<void> updateAlert(AlertModel alert) async {
    await _alertDao.updateAlert(alert);
  }

  /// Update alert priority
  Future<void> updateAlertPriority(int id, int priority) async {
    await _alertDao.updateAlertPriority(id, priority);
  }

  /// Delete an alert
  Future<void> deleteAlert(int id) async {
    await _alertDao.deleteAlert(id);
  }

  /// Delete alerts by type
  Future<void> deleteAlertsByType(String alertType) async {
    await _alertDao.deleteAlertsByType(alertType);
  }

  /// Delete old alerts
  Future<void> deleteOldAlerts(String beforeTimestamp) async {
    await _alertDao.deleteOldAlerts(beforeTimestamp);
  }

  /// Delete all alerts
  Future<void> deleteAllAlerts() async {
    await _alertDao.deleteAllAlerts();
  }

  /// Get count of critical alerts
  Future<int> getCriticalAlertCount() async {
    final alerts = await getCriticalAlerts();
    return alerts.length;
  }

  /// Get alerts grouped by priority
  Future<Map<int, List<AlertModel>>> getAlertsGroupedByPriority() async {
    final allAlerts = await getAllAlerts();
    final Map<int, List<AlertModel>> grouped = {};
    
    for (var alert in allAlerts) {
      if (!grouped.containsKey(alert.priority)) {
        grouped[alert.priority] = [];
      }
      grouped[alert.priority]!.add(alert);
    }
    
    return grouped;
  }

  /// Get alerts grouped by type
  Future<Map<String, List<AlertModel>>> getAlertsGroupedByType() async {
    final allAlerts = await getAllAlerts();
    final Map<String, List<AlertModel>> grouped = {};
    
    for (var alert in allAlerts) {
      if (!grouped.containsKey(alert.alertType)) {
        grouped[alert.alertType] = [];
      }
      grouped[alert.alertType]!.add(alert);
    }
    
    return grouped;
  }
}
