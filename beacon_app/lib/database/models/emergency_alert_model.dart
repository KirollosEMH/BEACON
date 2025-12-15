/// Model for persisted emergency alerts
class EmergencyAlertModel {
  final int? id;
  final String alertType; // 'sos', 'fire', 'medical', 'security'
  final String message;
  final String senderName;
  final String? senderPhone;
  final double? latitude;
  final double? longitude;
  final String? roomId;
  final DateTime timestamp;
  final bool acknowledged;

  EmergencyAlertModel({
    this.id,
    required this.alertType,
    required this.message,
    required this.senderName,
    this.senderPhone,
    this.latitude,
    this.longitude,
    this.roomId,
    required this.timestamp,
    this.acknowledged = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alertType': alertType,
      'message': message,
      'senderName': senderName,
      'senderPhone': senderPhone,
      'latitude': latitude,
      'longitude': longitude,
      'roomId': roomId,
      'timestamp': timestamp.toIso8601String(),
      'acknowledged': acknowledged ? 1 : 0,
    };
  }

  factory EmergencyAlertModel.fromMap(Map<String, dynamic> map) {
    return EmergencyAlertModel(
      id: map['id'] as int?,
      alertType: map['alertType'] as String,
      message: map['message'] as String,
      senderName: map['senderName'] as String,
      senderPhone: map['senderPhone'] as String?,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      roomId: map['roomId'] as String?,
      timestamp: DateTime.parse(map['timestamp'] as String),
      acknowledged: (map['acknowledged'] as int?) == 1,
    );
  }

  EmergencyAlertModel copyWith({
    int? id,
    String? alertType,
    String? message,
    String? senderName,
    String? senderPhone,
    double? latitude,
    double? longitude,
    String? roomId,
    DateTime? timestamp,
    bool? acknowledged,
  }) {
    return EmergencyAlertModel(
      id: id ?? this.id,
      alertType: alertType ?? this.alertType,
      message: message ?? this.message,
      senderName: senderName ?? this.senderName,
      senderPhone: senderPhone ?? this.senderPhone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      roomId: roomId ?? this.roomId,
      timestamp: timestamp ?? this.timestamp,
      acknowledged: acknowledged ?? this.acknowledged,
    );
  }
}
