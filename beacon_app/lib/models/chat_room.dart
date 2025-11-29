import 'dart:convert';

enum RoomRole { host, participant }
enum RoomStatus { active, closed }

class ChatRoom {
  final String id; // unique identifier (host deviceId + timestamp or uuid)
  final String name;
  final String hostDeviceId;
  final DateTime createdAt;
  final RoomStatus status;
  final bool isHost; // Flag to determine if current user is the host

  ChatRoom({
    required this.id,
    required this.name,
    required this.hostDeviceId,
    required this.createdAt,
    this.status = RoomStatus.active,
    required this.isHost,
  });

  ChatRoom copyWith({
    String? id,
    String? name,
    String? hostDeviceId,
    DateTime? createdAt,
    RoomStatus? status,
    bool? isHost,
  }) => ChatRoom(
        id: id ?? this.id,
        name: name ?? this.name,
        hostDeviceId: hostDeviceId ?? this.hostDeviceId,
        createdAt: createdAt ?? this.createdAt,
        status: status ?? this.status,
        isHost: isHost ?? this.isHost,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'hostDeviceId': hostDeviceId,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
        'isHost': isHost ? 1 : 0,
      };

  factory ChatRoom.fromMap(Map<String, dynamic> map) => ChatRoom(
        id: map['id'] as String,
        name: map['name'] as String,
        hostDeviceId: map['hostDeviceId'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        status: RoomStatus.values.firstWhere(
          (e) => e.name == map['status'],
          orElse: () => RoomStatus.active,
        ),
        isHost: (map['isHost'] as int? ?? 0) == 1,
      );

  String toJson() => jsonEncode(toMap());
  factory ChatRoom.fromJson(String source) => ChatRoom.fromMap(jsonDecode(source));
}