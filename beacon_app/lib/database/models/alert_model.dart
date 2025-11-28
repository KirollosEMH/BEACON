/// Represents an emergency alert in the system
/// Alerts are broadcast messages with priority levels
class AlertModel {
  final int? id;
  final String alertType;
  final String message;
  final String senderDeviceId;
  final String timestamp;
  final int priority;

  AlertModel({
    this.id,
    required this.alertType,
    required this.message,
    required this.senderDeviceId,
    required this.timestamp,
    required this.priority,
  });

  /// Converts alert object to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alertType': alertType,
      'message': message,
      'senderDeviceId': senderDeviceId,
      'timestamp': timestamp,
      'priority': priority,
    };
  }

  /// Creates alert object from database Map
  factory AlertModel.fromMap(Map<String, dynamic> map) {
    return AlertModel(
      id: map['id'] as int?,
      alertType: map['alertType'] as String,
      message: map['message'] as String,
      senderDeviceId: map['senderDeviceId'] as String,
      timestamp: map['timestamp'] as String,
      priority: map['priority'] as int,
    );
  }

  /// Creates a copy of this alert with updated fields
  AlertModel copyWith({
    int? id,
    String? alertType,
    String? message,
    String? senderDeviceId,
    String? timestamp,
    int? priority,
  }) {
    return AlertModel(
      id: id ?? this.id,
      alertType: alertType ?? this.alertType,
      message: message ?? this.message,
      senderDeviceId: senderDeviceId ?? this.senderDeviceId,
      timestamp: timestamp ?? this.timestamp,
      priority: priority ?? this.priority,
    );
  }

  /// Check if alert is critical priority
  bool get isCritical => priority >= 3;

  /// Check if alert is high priority
  bool get isHighPriority => priority >= 2;
}
