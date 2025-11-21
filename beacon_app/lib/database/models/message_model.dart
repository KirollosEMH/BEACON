/// Represents a message in the peer-to-peer communication system
/// Messages can be direct (to specific device) or broadcast (null receiver)
class MessageModel {
  final int? id;
  final String senderDeviceId;
  final String? receiverDeviceId;
  final String message;
  final String timestamp;
  final String messageType;
  final int delivered;

  MessageModel({
    this.id,
    required this.senderDeviceId,
    this.receiverDeviceId,
    required this.message,
    required this.timestamp,
    required this.messageType,
    required this.delivered,
  });

  /// Converts message object to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderDeviceId': senderDeviceId,
      'receiverDeviceId': receiverDeviceId,
      'message': message,
      'timestamp': timestamp,
      'messageType': messageType,
      'delivered': delivered,
    };
  }

  /// Creates message object from database Map
  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] as int?,
      senderDeviceId: map['senderDeviceId'] as String,
      receiverDeviceId: map['receiverDeviceId'] as String?,
      message: map['message'] as String,
      timestamp: map['timestamp'] as String,
      messageType: map['messageType'] as String,
      delivered: map['delivered'] as int,
    );
  }

  /// Creates a copy of this message with updated fields
  MessageModel copyWith({
    int? id,
    String? senderDeviceId,
    String? receiverDeviceId,
    String? message,
    String? timestamp,
    String? messageType,
    int? delivered,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderDeviceId: senderDeviceId ?? this.senderDeviceId,
      receiverDeviceId: receiverDeviceId ?? this.receiverDeviceId,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      messageType: messageType ?? this.messageType,
      delivered: delivered ?? this.delivered,
    );
  }

  /// Check if this is a broadcast message
  bool get isBroadcast => receiverDeviceId == null;

  /// Check if message has been delivered
  bool get isDelivered => delivered == 1;
}
