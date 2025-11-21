/// Represents a nearby device in the WiFi Direct network
/// Used for peer-to-peer communication in disaster scenarios
class DeviceModel {
  final String deviceId;
  final String deviceName;
  final String lastSeen;
  final int signalStrength;
  final String status;

  DeviceModel({
    required this.deviceId,
    required this.deviceName,
    required this.lastSeen,
    required this.signalStrength,
    required this.status,
  });

  /// Converts device object to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'deviceId': deviceId,
      'deviceName': deviceName,
      'lastSeen': lastSeen,
      'signalStrength': signalStrength,
      'status': status,
    };
  }

  /// Creates device object from database Map
  factory DeviceModel.fromMap(Map<String, dynamic> map) {
    return DeviceModel(
      deviceId: map['deviceId'] as String,
      deviceName: map['deviceName'] as String,
      lastSeen: map['lastSeen'] as String,
      signalStrength: map['signalStrength'] as int,
      status: map['status'] as String,
    );
  }

  /// Creates a copy of this device with updated fields
  DeviceModel copyWith({
    String? deviceId,
    String? deviceName,
    String? lastSeen,
    int? signalStrength,
    String? status,
  }) {
    return DeviceModel(
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      lastSeen: lastSeen ?? this.lastSeen,
      signalStrength: signalStrength ?? this.signalStrength,
      status: status ?? this.status,
    );
  }
}
