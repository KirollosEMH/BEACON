import 'dart:async';
import '../database/models/resource_request.dart';

/// Shared state manager for resource requests across the app
/// This ensures requests made in one place appear immediately everywhere
class RequestsStateManager {
  // Singleton pattern
  static final RequestsStateManager _instance = RequestsStateManager._internal();
  factory RequestsStateManager() => _instance;
  RequestsStateManager._internal();

  // Stream controller for broadcasting request updates
  final _requestsController = StreamController<List<ResourceRequest>>.broadcast();
  
  // Current list of requests
  List<ResourceRequest> _requests = [];

  /// Get stream to listen for request updates
  Stream<List<ResourceRequest>> get requestsStream => _requestsController.stream;

  /// Get current requests list
  List<ResourceRequest> get requests => List.unmodifiable(_requests);

  /// Initialize with existing requests
  void initializeRequests(List<ResourceRequest> initialRequests) {
    _requests = List.from(initialRequests);
    _notifyListeners();
  }

  /// Add a new request (when user submits from resources page)
  void addRequest(ResourceRequest request) {
    _requests.insert(0, request); // Add to beginning
    _notifyListeners();
  }

  /// Update an existing request
  void updateRequest(String requestId, ResourceRequest updatedRequest) {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = updatedRequest;
      _notifyListeners();
    }
  }

  /// Remove a request
  void removeRequest(String requestId) {
    _requests.removeWhere((r) => r.id == requestId);
    _notifyListeners();
  }

  /// Replace all requests (when fetching from backend)
  void setRequests(List<ResourceRequest> newRequests) {
    _requests = List.from(newRequests);
    _notifyListeners();
  }

  /// Update request status
  void updateRequestStatus({
    required String requestId,
    required RequestStatus newStatus,
    String? notes,
  }) {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
        notes: notes,
      );
      _notifyListeners();
    }
  }

  /// Notify all listeners about the change
  void _notifyListeners() {
    _requestsController.add(List.unmodifiable(_requests));
  }

  /// Dispose the manager
  void dispose() {
    _requestsController.close();
  }
}
