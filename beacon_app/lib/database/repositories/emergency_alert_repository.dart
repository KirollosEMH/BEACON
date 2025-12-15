import '../dao/emergency_alert_dao.dart';
import '../models/emergency_alert_model.dart';

class EmergencyAlertRepository {
  final EmergencyAlertDao _dao = EmergencyAlertDao();

  /// Save a new emergency alert
  Future<int> saveAlert(EmergencyAlertModel alert) async {
    return await _dao.insert(alert);
  }

  /// Get all alerts
  Future<List<EmergencyAlertModel>> getAllAlerts() async {
    return await _dao.getAll();
  }

  /// Get alerts by type (sos, fire, medical, security)
  Future<List<EmergencyAlertModel>> getAlertsByType(String alertType) async {
    return await _dao.getByType(alertType);
  }

  /// Get alerts for a specific room
  Future<List<EmergencyAlertModel>> getAlertsForRoom(String roomId) async {
    return await _dao.getByRoom(roomId);
  }

  /// Get unacknowledged alerts
  Future<List<EmergencyAlertModel>> getUnacknowledgedAlerts() async {
    return await _dao.getUnacknowledged();
  }

  /// Get recent alerts (last 24 hours)
  Future<List<EmergencyAlertModel>> getRecentAlerts() async {
    return await _dao.getRecent();
  }

  /// Acknowledge an alert
  Future<int> acknowledgeAlert(int id) async {
    return await _dao.acknowledge(id);
  }

  /// Delete an alert
  Future<int> deleteAlert(int id) async {
    return await _dao.delete(id);
  }

  /// Delete all alerts
  Future<int> deleteAllAlerts() async {
    return await _dao.deleteAll();
  }
}
