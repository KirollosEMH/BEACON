import 'dart:convert';

enum GroupMessageStatus { pending, sent, delivered, failed }

class GroupMessage {
  final String id; // uuid
  final String roomId;
  final String senderDeviceId;
  final String senderName;
  final String body;
  final DateTime timestamp;
  final GroupMessageStatus status;

  GroupMessage({
    required this.id,
    required this.roomId,
    required this.senderDeviceId,
    required this.senderName,
    required this.body,
    required this.timestamp,
    this.status = GroupMessageStatus.pending,
  });

  GroupMessage copyWith({
    String? id,
    String? roomId,
    String? senderDeviceId,
    String? senderName,
    String? body,
    DateTime? timestamp,
    GroupMessageStatus? status,
  }) => GroupMessage(
        id: id ?? this.id,
        roomId: roomId ?? this.roomId,
        senderDeviceId: senderDeviceId ?? this.senderDeviceId,
        senderName: senderName ?? this.senderName,
        body: body ?? this.body,
        timestamp: timestamp ?? this.timestamp,
        status: status ?? this.status,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'roomId': roomId,
        'senderDeviceId': senderDeviceId,
        'senderName': senderName,
        'body': body,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
      };

  factory GroupMessage.fromMap(Map<String, dynamic> map) => GroupMessage(
        id: map['id'] as String,
        roomId: map['roomId'] as String,
        senderDeviceId: map['senderDeviceId'] as String,
        senderName: map['senderName'] as String,
        body: map['body'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
        status: GroupMessageStatus.values.firstWhere(
          (e) => e.name == map['status'],
          orElse: () => GroupMessageStatus.sent,
        ),
      );

  String toJson() => jsonEncode(toMap());
  factory GroupMessage.fromJson(String source) => GroupMessage.fromMap(jsonDecode(source));
}