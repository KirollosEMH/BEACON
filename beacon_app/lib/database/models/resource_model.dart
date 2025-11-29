/// Represents a resource in the disaster response system
/// Resources can be requested or offered by users
class ResourceModel {
  final int? id;
  final int? userId;
  final String type;
  final String itemName;
  final String? quantity;
  final String? description;
  final String status;
  final String timestamp;
  final String? updatedAt;
  final bool isOffer; // true if offering, false if requesting
  final String? responderId; // ID of the user who responded to the request
  final String? notes; // Additional notes or reason for rejection

  ResourceModel({
    this.id,
    this.userId,
    required this.type,
    required this.itemName,
    this.quantity,
    this.description,
    required this.status,
    required this.timestamp,
    this.updatedAt,
    this.isOffer = false,
    this.responderId,
    this.notes,
  });

  /// Converts resource object to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'itemName': itemName,
      'quantity': quantity,
      'description': description,
      'status': status,
      'timestamp': timestamp,
      'updatedAt': updatedAt,
      'isOffer': isOffer ? 1 : 0,
      'responderId': responderId,
      'notes': notes,
    };
  }

  /// Creates resource object from database Map
  factory ResourceModel.fromMap(Map<String, dynamic> map) {
    return ResourceModel(
      id: map['id'] as int?,
      userId: map['userId'] as int?,
      type: map['type'] as String,
      itemName: map['itemName'] as String,
      quantity: map['quantity'] as String?,
      description: map['description'] as String?,
      status: map['status'] as String,
      timestamp: map['timestamp'] as String,
      updatedAt: map['updatedAt'] as String?,
      isOffer: (map['isOffer'] as int) == 1,
      responderId: map['responderId'] as String?,
      notes: map['notes'] as String?,
    );
  }

  /// Creates a copy of this resource with updated fields
  ResourceModel copyWith({
    int? id,
    int? userId,
    String? type,
    String? itemName,
    String? quantity,
    String? description,
    String? status,
    String? timestamp,
    String? updatedAt,
    bool? isOffer,
    String? responderId,
    String? notes,
  }) {
    return ResourceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      description: description ?? this.description,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      updatedAt: updatedAt ?? this.updatedAt,
      isOffer: isOffer ?? this.isOffer,
      responderId: responderId ?? this.responderId,
      notes: notes ?? this.notes,
    );
  }

  /// Check if resource is requested
  bool get isRequested => !isOffer;

  /// Check if resource is offered
  bool get isOffered => isOffer;

  /// Check if resource is pending
  bool get isPending => status == 'pending';

  /// Check if resource is approved
  bool get isApproved => status == 'approved';

  /// Check if resource is fulfilled
  bool get isFulfilled => status == 'fulfilled';

  /// Check if resource is rejected
  bool get isRejected => status == 'rejected';

  /// Get action text
  String get actionText => isOffer ? 'Offering' : 'Requesting';
}
