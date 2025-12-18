/// Represents a resource in the disaster response system
/// Resources can be requested or offered by users
class ResourceModel {
  final int? id;
  final int? userId;
  final String type;
  final int quantity;
  final String status;
  final String timestamp;
  
  // P2P sharing fields
  final String? deviceId;
  final String? deviceName;
  final String? senderPhoneNumber; // Phone number of the user offering/requesting
  final String? item; // Item name (e.g., 'Bandages', 'Water bottles')
  final String? action; // 'offer' or 'request'
  final String? category; // 'medical', 'shelter', 'food'
  final String? description;
  final String? responseStatus; // 'pending', 'accepted', 'rejected', 'fulfilled'
  final String? requestId; // For offers: links to the original request they're responding to

  ResourceModel({
    this.id,
    this.userId,
    required this.type,
    required this.quantity,
    required this.status,
    required this.timestamp,
    this.deviceId,
    this.deviceName,
    this.senderPhoneNumber,
    this.item,
    this.action,
    this.category,
    this.description,
    this.responseStatus,
    this.requestId,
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
      'deviceId': deviceId,
      'deviceName': deviceName,
      'senderPhoneNumber': senderPhoneNumber,
      'item': item,
      'action': action,
      'category': category,
      'description': description,
      'responseStatus': responseStatus,
      'requestId': requestId,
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
      deviceId: map['deviceId'] as String?,
      deviceName: map['deviceName'] as String?,
      senderPhoneNumber: map['senderPhoneNumber'] as String?,
      item: map['item'] as String?,
      action: map['action'] as String?,
      category: map['category'] as String?,
      description: map['description'] as String?,
      responseStatus: map['responseStatus'] as String?,
      requestId: map['requestId'] as String?,
    );
  }
  
  /// Creates resource from JSON (for nearby connections)
  factory ResourceModel.fromJson(Map<String, dynamic> json) {
    return ResourceModel(
      id: json['id'] as int?,
      userId: json['userId'] as int?,
      type: json['type'] as String,
      quantity: json['quantity'] as int,
      status: json['status'] as String,
      timestamp: json['timestamp'] as String,
      deviceId: json['deviceId'] as String?,
      deviceName: json['deviceName'] as String?,
      senderPhoneNumber: json['senderPhoneNumber'] as String?,
      item: json['item'] as String?,
      action: json['action'] as String?,
      category: json['category'] as String?,
      description: json['description'] as String?,
      responseStatus: json['responseStatus'] as String?,
      requestId: json['requestId'] as String?,
    );
  }
  
  /// Converts to JSON (for nearby connections)
  Map<String, dynamic> toJson() => toMap();

  /// Creates a copy of this resource with updated fields
  ResourceModel copyWith({
    int? id,
    int? userId,
    String? type,
    int? quantity,
    String? status,
    String? timestamp,
    String? deviceId,
    String? deviceName,
    String? senderPhoneNumber,
    String? item,
    String? action,
    String? category,
    String? description,
    String? responseStatus,
    String? requestId,
  }) {
    return ResourceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      senderPhoneNumber: senderPhoneNumber ?? this.senderPhoneNumber,
      item: item ?? this.item,
      action: action ?? this.action,
      category: category ?? this.category,
      description: description ?? this.description,
      responseStatus: responseStatus ?? this.responseStatus,
      requestId: requestId ?? this.requestId,
    );
  }

  /// Check if resource is requested
  bool get isRequested => status == 'requested' || action == 'request';

  /// Check if resource is offered
  bool get isOffered => status == 'offered' || action == 'offer';

  /// Check if resource is fulfilled
  bool get isFulfilled => status == 'fulfilled' || responseStatus == 'fulfilled';
  
  /// Check if action is offer
  bool get isOffer => action == 'offer';
  
  /// Check if action is request
  bool get isRequest => action == 'request';
  
  /// Check if response is pending
  bool get isPending => responseStatus == 'pending';
  
  /// Check if response is accepted
  bool get isAccepted => responseStatus == 'accepted';
  
  /// Check if response is rejected
  bool get isRejected => responseStatus == 'rejected';
}
