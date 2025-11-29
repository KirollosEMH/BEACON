import 'dart:convert';

class PeerProfile {
  final String deviceId; // endpoint/device identifier
  final String displayName;
  final String? bloodType;
  final String? primaryPhone;
  final DateTime lastSeen;

  PeerProfile({
    required this.deviceId,
    required this.displayName,
    this.bloodType,
    this.primaryPhone,
    required this.lastSeen,
  });

  PeerProfile copyWith({
    String? deviceId,
    String? displayName,
    String? bloodType,
    String? primaryPhone,
    DateTime? lastSeen,
  }) => PeerProfile(
        deviceId: deviceId ?? this.deviceId,
        displayName: displayName ?? this.displayName,
        bloodType: bloodType ?? this.bloodType,
        primaryPhone: primaryPhone ?? this.primaryPhone,
        lastSeen: lastSeen ?? this.lastSeen,
      );

  Map<String, dynamic> toMap() => {
        'deviceId': deviceId,
        'displayName': displayName,
        'bloodType': bloodType,
        'primaryPhone': primaryPhone,
        'lastSeen': lastSeen.toIso8601String(),
      };

  factory PeerProfile.fromMap(Map<String, dynamic> map) => PeerProfile(
        deviceId: map['deviceId'] as String,
        displayName: map['displayName'] as String,
        bloodType: map['bloodType'] as String?,
        primaryPhone: map['primaryPhone'] as String?,
        lastSeen: DateTime.parse(map['lastSeen'] as String),
      );

  String toJson() => jsonEncode(toMap());
  factory PeerProfile.fromJson(String source) => PeerProfile.fromMap(jsonDecode(source));
}