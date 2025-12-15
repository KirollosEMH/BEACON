/// Model for room history - tracking joined rooms
class RoomHistoryModel {
  final int? id;
  final String roomName;
  final String? hostName;
  final DateTime joinedAt;
  final DateTime? leftAt;
  final int? participantCount;
  final bool isFavorite;

  RoomHistoryModel({
    this.id,
    required this.roomName,
    this.hostName,
    required this.joinedAt,
    this.leftAt,
    this.participantCount,
    this.isFavorite = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomName': roomName,
      'hostName': hostName,
      'joinedAt': joinedAt.toIso8601String(),
      'leftAt': leftAt?.toIso8601String(),
      'participantCount': participantCount,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  factory RoomHistoryModel.fromMap(Map<String, dynamic> map) {
    return RoomHistoryModel(
      id: map['id'] as int?,
      roomName: map['roomName'] as String,
      hostName: map['hostName'] as String?,
      joinedAt: DateTime.parse(map['joinedAt'] as String),
      leftAt: map['leftAt'] != null ? DateTime.parse(map['leftAt'] as String) : null,
      participantCount: map['participantCount'] as int?,
      isFavorite: (map['isFavorite'] as int?) == 1,
    );
  }

  RoomHistoryModel copyWith({
    int? id,
    String? roomName,
    String? hostName,
    DateTime? joinedAt,
    DateTime? leftAt,
    int? participantCount,
    bool? isFavorite,
  }) {
    return RoomHistoryModel(
      id: id ?? this.id,
      roomName: roomName ?? this.roomName,
      hostName: hostName ?? this.hostName,
      joinedAt: joinedAt ?? this.joinedAt,
      leftAt: leftAt ?? this.leftAt,
      participantCount: participantCount ?? this.participantCount,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
