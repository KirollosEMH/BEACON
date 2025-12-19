import 'package:flutter/material.dart';

/// Status of a resource request
enum RequestStatus {
  pending,
  approved,
  fulfilled,
  rejected,
}

extension RequestStatusExtension on RequestStatus {
  String get displayName {
    switch (this) {
      case RequestStatus.pending:
        return 'Pending';
      case RequestStatus.approved:
        return 'Approved';
      case RequestStatus.fulfilled:
        return 'Fulfilled';
      case RequestStatus.rejected:
        return 'Rejected';
    }
  }

  Color get color {
    switch (this) {
      case RequestStatus.pending:
        return Colors.orange;
      case RequestStatus.approved:
        return Colors.blue;
      case RequestStatus.fulfilled:
        return Colors.green;
      case RequestStatus.rejected:
        return Colors.red;
    }
  }

  IconData get icon {
    switch (this) {
      case RequestStatus.pending:
        return Icons.access_time;
      case RequestStatus.approved:
        return Icons.check_circle_outline;
      case RequestStatus.fulfilled:
        return Icons.check_circle;
      case RequestStatus.rejected:
        return Icons.cancel;
    }
  }
}

/// Type of resource
enum ResourceType {
  medical,
  shelter,
  food,
}

extension ResourceTypeExtension on ResourceType {
  String get displayName {
    switch (this) {
      case ResourceType.medical:
        return 'Medical';
      case ResourceType.shelter:
        return 'Shelter';
      case ResourceType.food:
        return 'Food';
    }
  }

  IconData get icon {
    switch (this) {
      case ResourceType.medical:
        return Icons.medical_services;
      case ResourceType.shelter:
        return Icons.house_rounded;
      case ResourceType.food:
        return Icons.restaurant;
    }
  }
}

/// Model for resource requests (both requesting and offering)
/// 
/// Workflow:
/// 1. User A offers a resource (isOffer = true, status = pending until visible)
/// 2. User B requests that resource (isOffer = false, status = pending)
/// 3. User A (the offerer) approves/rejects User B's request
/// 4. Coordinators/Admins can also approve/reject requests
/// 
/// Special case - Shelter:
/// - Only offers are created (people offer shelter space)
/// - Others can see available shelters and request them
class ResourceRequest {
  final String id;
  final String userId;
  final ResourceType type;
  final String itemName;
  final String? quantity;
  final String? description;
  final RequestStatus status;
  final DateTime requestedAt;
  final DateTime? updatedAt;
  final bool isOffer; // true if offering, false if requesting
  final String? responderId; // ID of the user who responded to the request (offerer or coordinator)
  final String? notes; // Additional notes or reason for rejection

  ResourceRequest({
    required this.id,
    required this.userId,
    required this.type,
    required this.itemName,
    this.quantity,
    this.description,
    this.status = RequestStatus.pending,
    required this.requestedAt,
    this.updatedAt,
    this.isOffer = false,
    this.responderId,
    this.notes,
  });

  ResourceRequest copyWith({
    String? id,
    String? userId,
    ResourceType? type,
    String? itemName,
    String? quantity,
    String? description,
    RequestStatus? status,
    DateTime? requestedAt,
    DateTime? updatedAt,
    bool? isOffer,
    String? responderId,
    String? notes,
  }) {
    return ResourceRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      description: description ?? this.description,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isOffer: isOffer ?? this.isOffer,
      responderId: responderId ?? this.responderId,
      notes: notes ?? this.notes,
    );
  }

  String get actionText => isOffer ? 'Offering' : 'Requesting';
}
