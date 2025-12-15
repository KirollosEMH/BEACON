/// Model for persisted resource offers/requests
class SavedResourceModel {
  final int? id;
  final String? roomId;
  final String type; // 'offer' or 'request'
  final String category; // 'Medical', 'Food', 'Shelter', etc.
  final String item;
  final int quantity;
  final String? description;
  final String? urgency; // 'Low', 'Medium', 'High', 'Critical'
  final String ownerName;
  final String? ownerPhone;
  final String status; // 'active', 'fulfilled', 'expired'
  final DateTime timestamp;

  SavedResourceModel({
    this.id,
    this.roomId,
    required this.type,
    required this.category,
    required this.item,
    required this.quantity,
    this.description,
    this.urgency,
    required this.ownerName,
    this.ownerPhone,
    this.status = 'active',
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomId': roomId,
      'type': type,
      'category': category,
      'item': item,
      'quantity': quantity,
      'description': description,
      'urgency': urgency,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory SavedResourceModel.fromMap(Map<String, dynamic> map) {
    return SavedResourceModel(
      id: map['id'] as int?,
      roomId: map['roomId'] as String?,
      type: map['type'] as String,
      category: map['category'] as String,
      item: map['item'] as String,
      quantity: map['quantity'] as int,
      description: map['description'] as String?,
      urgency: map['urgency'] as String?,
      ownerName: map['ownerName'] as String,
      ownerPhone: map['ownerPhone'] as String?,
      status: map['status'] as String? ?? 'active',
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  SavedResourceModel copyWith({
    int? id,
    String? roomId,
    String? type,
    String? category,
    String? item,
    int? quantity,
    String? description,
    String? urgency,
    String? ownerName,
    String? ownerPhone,
    String? status,
    DateTime? timestamp,
  }) {
    return SavedResourceModel(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      type: type ?? this.type,
      category: category ?? this.category,
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      description: description ?? this.description,
      urgency: urgency ?? this.urgency,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
