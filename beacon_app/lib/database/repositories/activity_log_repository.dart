import '../dao/activity_log_dao.dart';
import '../models/activity_log_model.dart';

/// Repository for activity log operations
/// Provides business logic layer between ViewModels and DAO
class ActivityLogRepository {
  final ActivityLogDao _activityLogDao = ActivityLogDao();

  /// Log a new activity
  Future<int> logActivity(ActivityLogModel log) async {
    return await _activityLogDao.logEvent(log);
  }

  /// Quick log with event type and description
  Future<int> quickLog(String eventType, String description) async {
    return await _activityLogDao.quickLog(eventType, description);
  }

  /// Get all activity logs
  Future<List<ActivityLogModel>> getAllLogs() async {
    return await _activityLogDao.getAllEvents();
  }

  /// Get logs by event type
  Future<List<ActivityLogModel>> getLogsByType(String eventType) async {
    return await _activityLogDao.getEventsByType(eventType);
  }

  /// Get recent logs
  Future<List<ActivityLogModel>> getRecentLogs(int limit) async {
    return await _activityLogDao.getRecentEvents(limit);
  }

  /// Get logs within time range
  Future<List<ActivityLogModel>> getLogsByTimeRange(
    String startTimestamp,
    String endTimestamp,
  ) async {
    return await _activityLogDao.getEventsByTimeRange(startTimestamp, endTimestamp);
  }

  /// Get a specific log
  Future<ActivityLogModel?> getLog(int id) async {
    return await _activityLogDao.getEvent(id);
  }

  /// Update a log
  Future<void> updateLog(ActivityLogModel log) async {
    await _activityLogDao.updateEvent(log);
  }

  /// Delete a log
  Future<void> deleteLog(int id) async {
    await _activityLogDao.deleteEvent(id);
  }

  /// Delete logs by type
  Future<void> deleteLogsByType(String eventType) async {
    await _activityLogDao.deleteEventsByType(eventType);
  }

  /// Delete old logs
  Future<void> deleteOldLogs(String beforeTimestamp) async {
    await _activityLogDao.deleteOldEvents(beforeTimestamp);
  }

  /// Delete all logs
  Future<void> deleteAllLogs() async {
    await _activityLogDao.deleteAllEvents();
  }

  /// Get count of logs by type
  Future<int> getLogCountByType(String eventType) async {
    return await _activityLogDao.getEventCountByType(eventType);
  }

  /// Get total log count
  Future<int> getTotalLogCount() async {
    return await _activityLogDao.getTotalEventCount();
  }

  /// Log user action
  Future<void> logUserAction(String action, String details) async {
    await quickLog('user_action', '$action: $details');
  }

  /// Log system event
  Future<void> logSystemEvent(String event, String details) async {
    await quickLog('system_event', '$event: $details');
  }

  /// Log error
  Future<void> logError(String error, String details) async {
    await quickLog('error', '$error: $details');
  }

  /// Log network event
  Future<void> logNetworkEvent(String event, String details) async {
    await quickLog('network', '$event: $details');
  }

  /// Log message event
  Future<void> logMessageEvent(String event, String details) async {
    await quickLog('message', '$event: $details');
  }

  /// Get logs grouped by type
  Future<Map<String, List<ActivityLogModel>>> getLogsGroupedByType() async {
    final allLogs = await getAllLogs();
    final Map<String, List<ActivityLogModel>> grouped = {};
    
    for (var log in allLogs) {
      if (!grouped.containsKey(log.eventType)) {
        grouped[log.eventType] = [];
      }
      grouped[log.eventType]!.add(log);
    }
    
    return grouped;
  }
}
