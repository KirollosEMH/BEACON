/// Represents a resource in the disaster response system
/// Resources can be requested or offered by users
class ResourceModel {
  final int? id;
  final int? userId;
  final String type;
  final int quantity;
  final String status;
  final String timestamp;

  ResourceModel({
    this.id,
    this.userId,
    required this.type,
    required this.quantity,
    required this.status,
    required this.timestamp,
  });

  /// Converts resource object to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'quantity': quantity,
      'status': status,
      'timestamp': timestamp,
    };
  }

  /// Creates resource object from database Map
  factory ResourceModel.fromMap(Map<String, dynamic> map) {
    return ResourceModel(
      id: map['id'] as int?,
      userId: map['userId'] as int?,
      type: map['type'] as String,
      quantity: map['quantity'] as int,
      status: map['status'] as String,
      timestamp: map['timestamp'] as String,
    );
  }

  /// Creates a copy of this resource with updated fields
  ResourceModel copyWith({
    int? id,
    int? userId,
    String? type,
    int? quantity,
    String? status,
    String? timestamp,
  }) {
    return ResourceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// Check if resource is requested
  bool get isRequested => status == 'requested';

  /// Check if resource is offered
  bool get isOffered => status == 'offered';

  /// Check if resource is fulfilled
  bool get isFulfilled => status == 'fulfilled';
}
