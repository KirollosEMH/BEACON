import 'package:flutter/foundation.dart';
import '../models/alert_model.dart';
import '../repositories/alert_repository.dart';

/// ViewModel for alert management
/// Handles UI state and business logic for emergency alerts
class AlertViewModel extends ChangeNotifier {
  final AlertRepository _repository = AlertRepository();

  List<AlertModel> _alerts = [];
  bool _isLoading = false;
  String? _error;

  List<AlertModel> get alerts => _alerts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get critical alerts
  List<AlertModel> get criticalAlerts =>
      _alerts.where((alert) => alert.isCritical).toList();

  /// Get high priority alerts
  List<AlertModel> get highPriorityAlerts =>
      _alerts.where((alert) => alert.isHighPriority).toList();

  /// Get alert count
  int get alertCount => _alerts.length;

  /// Get critical alert count
  int get criticalAlertCount => criticalAlerts.length;

  /// Load all alerts from database
  Future<void> loadAlerts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _alerts = await _repository.getAllAlerts();
      debugPrint('[AlertVM] Loaded ${_alerts.length} alerts');
    } catch (e) {
      _error = 'Failed to load alerts: $e';
      debugPrint('[AlertVM] Error loading alerts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load alerts by type
  Future<void> loadAlertsByType(String alertType) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _alerts = await _repository.getAlertsByType(alertType);
      debugPrint('[AlertVM] Loaded ${_alerts.length} alerts of type: $alertType');
    } catch (e) {
      _error = 'Failed to load alerts: $e';
      debugPrint('[AlertVM] Error loading alerts by type: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load critical alerts only
  Future<void> loadCriticalAlerts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _alerts = await _repository.getCriticalAlerts();
      debugPrint('[AlertVM] Loaded ${_alerts.length} critical alerts');
    } catch (e) {
      _error = 'Failed to load critical alerts: $e';
      debugPrint('[AlertVM] Error loading critical alerts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create and record a new alert
  Future<int?> recordAlert({
    required String alertType,
    required String message,
    required String senderDeviceId,
    required int priority,
  }) async {
    try {
      final alert = AlertModel(
        alertType: alertType,
        message: message,
        senderDeviceId: senderDeviceId,
        timestamp: DateTime.now().toIso8601String(),
        priority: priority,
      );

      final id = await _repository.createAlert(alert);
      await loadAlerts();
      debugPrint('[AlertVM] Alert recorded: ID $id, Type: $alertType, Priority: $priority');
      return id;
    } catch (e) {
      _error = 'Failed to record alert: $e';
      debugPrint('[AlertVM] Error recording alert: $e');
      notifyListeners();
      return null;
    }
  }

  /// Create a critical alert
  Future<int?> createCriticalAlert({
    required String alertType,
    required String message,
    required String senderDeviceId,
  }) async {
    return await recordAlert(
      alertType: alertType,
      message: message,
      senderDeviceId: senderDeviceId,
      priority: 3,
    );
  }

  /// Create a high priority alert
  Future<int?> createHighPriorityAlert({
    required String alertType,
    required String message,
    required String senderDeviceId,
  }) async {
    return await recordAlert(
      alertType: alertType,
      message: message,
      senderDeviceId: senderDeviceId,
      priority: 2,
    );
  }

  /// Create a normal alert
  Future<int?> createNormalAlert({
    required String alertType,
    required String message,
    required String senderDeviceId,
  }) async {
    return await recordAlert(
      alertType: alertType,
      message: message,
      senderDeviceId: senderDeviceId,
      priority: 1,
    );
  }

  /// Update alert priority
  Future<void> updateAlertPriority(int id, int priority) async {
    try {
      await _repository.updateAlertPriority(id, priority);
      await loadAlerts();
      debugPrint('[AlertVM] Alert priority updated: ID $id to $priority');
    } catch (e) {
      _error = 'Failed to update alert priority: $e';
      debugPrint('[AlertVM] Error updating alert priority: $e');
      notifyListeners();
    }
  }

  /// Delete an alert
  Future<void> deleteAlert(int id) async {
    try {
      await _repository.deleteAlert(id);
      _alerts.removeWhere((alert) => alert.id == id);
      debugPrint('[AlertVM] Alert deleted: ID $id');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete alert: $e';
      debugPrint('[AlertVM] Error deleting alert: $e');
      notifyListeners();
    }
  }

  /// Delete alerts by type
  Future<void> deleteAlertsByType(String alertType) async {
    try {
      await _repository.deleteAlertsByType(alertType);
      await loadAlerts();
      debugPrint('[AlertVM] Alerts deleted by type: $alertType');
    } catch (e) {
      _error = 'Failed to delete alerts: $e';
      debugPrint('[AlertVM] Error deleting alerts by type: $e');
      notifyListeners();
    }
  }

  /// Clear all alerts
  Future<void> clearAllAlerts() async {
    try {
      await _repository.deleteAllAlerts();
      _alerts.clear();
      debugPrint('[AlertVM] All alerts cleared');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear alerts: $e';
      debugPrint('[AlertVM] Error clearing alerts: $e');
      notifyListeners();
    }
  }

  /// Get recent alerts
  Future<List<AlertModel>> getRecentAlerts(int limit) async {
    try {
      return await _repository.getRecentAlerts(limit);
    } catch (e) {
      debugPrint('[AlertVM] Error getting recent alerts: $e');
      return [];
    }
  }

  /// Get alerts from a sender
  Future<List<AlertModel>> getAlertsFromSender(String senderDeviceId) async {
    try {
      return await _repository.getAlertsFromSender(senderDeviceId);
    } catch (e) {
      debugPrint('[AlertVM] Error getting alerts from sender: $e');
      return [];
    }
  }

  /// Get alerts grouped by priority
  Future<Map<int, List<AlertModel>>> getAlertsGroupedByPriority() async {
    try {
      return await _repository.getAlertsGroupedByPriority();
    } catch (e) {
      debugPrint('[AlertVM] Error grouping alerts by priority: $e');
      return {};
    }
  }

  /// Find alert by ID
  AlertModel? findAlert(int id) {
    try {
      return _alerts.firstWhere((alert) => alert.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
