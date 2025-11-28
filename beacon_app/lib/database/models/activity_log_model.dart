/// Represents an activity log entry in the system
/// Used for tracking all events and actions in the app
class ActivityLogModel {
  final int? id;
  final String eventType;
  final String description;
  final String timestamp;

  ActivityLogModel({
    this.id,
    required this.eventType,
    required this.description,
    required this.timestamp,
  });

  /// Converts activity log object to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'eventType': eventType,
      'description': description,
      'timestamp': timestamp,
    };
  }

  /// Creates activity log object from database Map
  factory ActivityLogModel.fromMap(Map<String, dynamic> map) {
    return ActivityLogModel(
      id: map['id'] as int?,
      eventType: map['eventType'] as String,
      description: map['description'] as String,
      timestamp: map['timestamp'] as String,
    );
  }

  /// Creates a copy of this activity log with updated fields
  ActivityLogModel copyWith({
    int? id,
    String? eventType,
    String? description,
    String? timestamp,
  }) {
    return ActivityLogModel(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
