/// Model for persisted chat messages
class ChatHistoryModel {
  final int? id;
  final String roomId;
  final String roomName;
  final String senderName;
  final String? senderPhone;
  final String message;
  final String messageType; // 'text', 'emergency', 'system'
  final bool isOwnMessage;
  final DateTime timestamp;
  final bool synced;

  ChatHistoryModel({
    this.id,
    required this.roomId,
    required this.roomName,
    required this.senderName,
    this.senderPhone,
    required this.message,
    required this.messageType,
    required this.isOwnMessage,
    required this.timestamp,
    this.synced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomId': roomId,
      'roomName': roomName,
      'senderName': senderName,
      'senderPhone': senderPhone,
      'message': message,
      'messageType': messageType,
      'isOwnMessage': isOwnMessage ? 1 : 0,
      'timestamp': timestamp.toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  factory ChatHistoryModel.fromMap(Map<String, dynamic> map) {
    return ChatHistoryModel(
      id: map['id'] as int?,
      roomId: map['roomId'] as String,
      roomName: map['roomName'] as String,
      senderName: map['senderName'] as String,
      senderPhone: map['senderPhone'] as String?,
      message: map['message'] as String,
      messageType: map['messageType'] as String,
      isOwnMessage: (map['isOwnMessage'] as int) == 1,
      timestamp: DateTime.parse(map['timestamp'] as String),
      synced: (map['synced'] as int?) == 1,
    );
  }

  ChatHistoryModel copyWith({
    int? id,
    String? roomId,
    String? roomName,
    String? senderName,
    String? senderPhone,
    String? message,
    String? messageType,
    bool? isOwnMessage,
    DateTime? timestamp,
    bool? synced,
  }) {
    return ChatHistoryModel(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      roomName: roomName ?? this.roomName,
      senderName: senderName ?? this.senderName,
      senderPhone: senderPhone ?? this.senderPhone,
      message: message ?? this.message,
      messageType: messageType ?? this.messageType,
      isOwnMessage: isOwnMessage ?? this.isOwnMessage,
      timestamp: timestamp ?? this.timestamp,
      synced: synced ?? this.synced,
    );
  }
}
