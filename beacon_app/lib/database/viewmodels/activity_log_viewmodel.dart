import 'package:flutter/foundation.dart';
import '../models/activity_log_model.dart';
import '../repositories/activity_log_repository.dart';

/// ViewModel for activity log management
/// Handles UI state and business logic for system activity logging
class ActivityLogViewModel extends ChangeNotifier {
  final ActivityLogRepository _repository = ActivityLogRepository();

  List<ActivityLogModel> _logs = [];
  bool _isLoading = false;
  String? _error;

  List<ActivityLogModel> get logs => _logs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get log count
  int get logCount => _logs.length;

  /// Load all activity logs from database
  Future<void> loadLogs() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _logs = await _repository.getAllLogs();
      debugPrint('[ActivityLogVM] Loaded ${_logs.length} activity logs');
    } catch (e) {
      _error = 'Failed to load logs: $e';
      debugPrint('[ActivityLogVM] Error loading logs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load logs by event type
  Future<void> loadLogsByType(String eventType) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _logs = await _repository.getLogsByType(eventType);
      debugPrint('[ActivityLogVM] Loaded ${_logs.length} logs of type: $eventType');
    } catch (e) {
      _error = 'Failed to load logs: $e';
      debugPrint('[ActivityLogVM] Error loading logs by type: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load recent logs
  Future<void> loadRecentLogs(int limit) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _logs = await _repository.getRecentLogs(limit);
      debugPrint('[ActivityLogVM] Loaded ${_logs.length} recent logs');
    } catch (e) {
      _error = 'Failed to load recent logs: $e';
      debugPrint('[ActivityLogVM] Error loading recent logs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Log a new activity
  Future<int?> logActivity(String eventType, String description) async {
    try {
      final id = await _repository.quickLog(eventType, description);
      await loadLogs();
      debugPrint('[ActivityLogVM] Activity logged: $eventType - $description');
      return id;
    } catch (e) {
      _error = 'Failed to log activity: $e';
      debugPrint('[ActivityLogVM] Error logging activity: $e');
      notifyListeners();
      return null;
    }
  }

  /// Log user action
  Future<void> logUserAction(String action, String details) async {
    await _repository.logUserAction(action, details);
    debugPrint('[ActivityLogVM] User action logged: $action');
  }

  /// Log system event
  Future<void> logSystemEvent(String event, String details) async {
    await _repository.logSystemEvent(event, details);
    debugPrint('[ActivityLogVM] System event logged: $event');
  }

  /// Log error
  Future<void> logError(String error, String details) async {
    await _repository.logError(error, details);
    debugPrint('[ActivityLogVM] Error logged: $error');
  }

  /// Log network event
  Future<void> logNetworkEvent(String event, String details) async {
    await _repository.logNetworkEvent(event, details);
    debugPrint('[ActivityLogVM] Network event logged: $event');
  }

  /// Log message event
  Future<void> logMessageEvent(String event, String details) async {
    await _repository.logMessageEvent(event, details);
    debugPrint('[ActivityLogVM] Message event logged: $event');
  }

  /// Delete a log
  Future<void> deleteLog(int id) async {
    try {
      await _repository.deleteLog(id);
      _logs.removeWhere((log) => log.id == id);
      debugPrint('[ActivityLogVM] Log deleted: ID $id');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete log: $e';
      debugPrint('[ActivityLogVM] Error deleting log: $e');
      notifyListeners();
    }
  }

  /// Delete logs by type
  Future<void> deleteLogsByType(String eventType) async {
    try {
      await _repository.deleteLogsByType(eventType);
      await loadLogs();
      debugPrint('[ActivityLogVM] Logs deleted by type: $eventType');
    } catch (e) {
      _error = 'Failed to delete logs: $e';
      debugPrint('[ActivityLogVM] Error deleting logs by type: $e');
      notifyListeners();
    }
  }

  /// Delete old logs
  Future<void> deleteOldLogs(DateTime beforeDate) async {
    try {
      final timestamp = beforeDate.toIso8601String();
      await _repository.deleteOldLogs(timestamp);
      await loadLogs();
      debugPrint('[ActivityLogVM] Old logs deleted before: $timestamp');
    } catch (e) {
      _error = 'Failed to delete old logs: $e';
      debugPrint('[ActivityLogVM] Error deleting old logs: $e');
      notifyListeners();
    }
  }

  /// Clear all logs
  Future<void> clearAllLogs() async {
    try {
      await _repository.deleteAllLogs();
      _logs.clear();
      debugPrint('[ActivityLogVM] All logs cleared');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear logs: $e';
      debugPrint('[ActivityLogVM] Error clearing logs: $e');
      notifyListeners();
    }
  }

  /// Get log counts by type
  Future<Map<String, List<ActivityLogModel>>> getLogsGroupedByType() async {
    try {
      return await _repository.getLogsGroupedByType();
    } catch (e) {
      debugPrint('[ActivityLogVM] Error grouping logs by type: $e');
      return {};
    }
  }

  /// Get total log count
  Future<int> getTotalLogCount() async {
    try {
      return await _repository.getTotalLogCount();
    } catch (e) {
      debugPrint('[ActivityLogVM] Error getting total log count: $e');
      return 0;
    }
  }

  /// Find log by ID
  ActivityLogModel? findLog(int id) {
    try {
      return _logs.firstWhere((log) => log.id == id);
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
