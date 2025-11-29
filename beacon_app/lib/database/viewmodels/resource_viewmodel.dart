import 'package:flutter/foundation.dart';
import '../models/resource_model.dart';
import '../repositories/resource_repository.dart';

/// ViewModel for resource management
/// Handles UI state and business logic for disaster resources
class ResourceViewModel extends ChangeNotifier {
  final ResourceRepository _repository = ResourceRepository();

  List<ResourceModel> _resources = [];
  bool _isLoading = false;
  String? _error;

  List<ResourceModel> get resources => _resources;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get requested resources (not offers)
  List<ResourceModel> get requestedResources =>
      _resources.where((r) => r.isRequested).toList();

  /// Get offered resources
  List<ResourceModel> get offeredResources =>
      _resources.where((r) => r.isOffered).toList();

  /// Get pending resources
  List<ResourceModel> get pendingResources =>
      _resources.where((r) => r.isPending).toList();

  /// Get approved resources
  List<ResourceModel> get approvedResources =>
      _resources.where((r) => r.isApproved).toList();

  /// Get fulfilled resources
  List<ResourceModel> get fulfilledResources =>
      _resources.where((r) => r.isFulfilled).toList();

  /// Get rejected resources
  List<ResourceModel> get rejectedResources =>
      _resources.where((r) => r.isRejected).toList();

  /// Get resource count
  int get resourceCount => _resources.length;

  /// Load all resources from database
  Future<void> loadResources() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _resources = await _repository.getAllResources();
      debugPrint('[ResourceVM] Loaded ${_resources.length} resources');
    } catch (e) {
      _error = 'Failed to load resources: $e';
      debugPrint('[ResourceVM] Error loading resources: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load resources by status
  Future<void> loadResourcesByStatus(String status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _resources = await _repository.getResourcesByStatus(status);
      debugPrint('[ResourceVM] Loaded ${_resources.length} resources with status: $status');
    } catch (e) {
      _error = 'Failed to load resources: $e';
      debugPrint('[ResourceVM] Error loading resources by status: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load resources by type
  Future<void> loadResourcesByType(String type) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _resources = await _repository.getResourcesByType(type);
      debugPrint('[ResourceVM] Loaded ${_resources.length} resources of type: $type');
    } catch (e) {
      _error = 'Failed to load resources: $e';
      debugPrint('[ResourceVM] Error loading resources by type: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new resource
  Future<int?> addResource({
    int? userId,
    required String type,
    required String itemName,
    String? quantity,
    String? description,
    required String status,
    bool isOffer = false,
    String? responderId,
    String? notes,
  }) async {
    try {
      final resource = ResourceModel(
        userId: userId,
        type: type,
        itemName: itemName,
        quantity: quantity,
        description: description,
        status: status,
        timestamp: DateTime.now().toIso8601String(),
        isOffer: isOffer,
        responderId: responderId,
        notes: notes,
      );

      final id = await _repository.addResource(resource);
      await loadResources();
      debugPrint('[ResourceVM] Resource added: ID $id, Type: $type, Item: $itemName, IsOffer: $isOffer');
      return id;
    } catch (e) {
      _error = 'Failed to add resource: $e';
      debugPrint('[ResourceVM] Error adding resource: $e');
      notifyListeners();
      return null;
    }
  }

  /// Request a resource
  Future<int?> requestResource({
    int? userId,
    required String type,
    required String itemName,
    String? quantity,
    String? description,
  }) async {
    return await addResource(
      userId: userId,
      type: type,
      itemName: itemName,
      quantity: quantity,
      description: description,
      status: 'pending',
      isOffer: false,
    );
  }

  /// Offer a resource
  Future<int?> offerResource({
    int? userId,
    required String type,
    required String itemName,
    String? quantity,
    String? description,
  }) async {
    return await addResource(
      userId: userId,
      type: type,
      itemName: itemName,
      quantity: quantity,
      description: description,
      status: 'pending',
      isOffer: true,
    );
  }

  /// Load user's resources (both requests and offers)
  Future<void> loadUserResources(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _resources = await _repository.getUserAllActivity(userId);
      debugPrint('[ResourceVM] Loaded ${_resources.length} resources for user $userId');
    } catch (e) {
      _error = 'Failed to load user resources: $e';
      debugPrint('[ResourceVM] Error loading user resources: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update resource status
  Future<void> updateResourceStatus(int id, String status) async {
    try {
      await _repository.updateResourceStatus(id, status);
      await loadResources();
      debugPrint('[ResourceVM] Resource status updated: ID $id to $status');
    } catch (e) {
      _error = 'Failed to update resource status: $e';
      debugPrint('[ResourceVM] Error updating resource status: $e');
      notifyListeners();
    }
  }

  /// Fulfill a resource
  Future<void> fulfillResource(int id) async {
    try {
      await _repository.fulfillResource(id);
      await loadResources();
      debugPrint('[ResourceVM] Resource fulfilled: ID $id');
    } catch (e) {
      _error = 'Failed to fulfill resource: $e';
      debugPrint('[ResourceVM] Error fulfilling resource: $e');
      notifyListeners();
    }
  }

  /// Update resource quantity
  Future<void> updateQuantity(int id, String quantity) async {
    try {
      await _repository.updateResourceQuantity(id, int.tryParse(quantity) ?? 0);
      await loadResources();
      debugPrint('[ResourceVM] Resource quantity updated: ID $id to $quantity');
    } catch (e) {
      _error = 'Failed to update quantity: $e';
      debugPrint('[ResourceVM] Error updating quantity: $e');
      notifyListeners();
    }
  }

  /// Update resource with notes (for rejection, approval, etc.)
  Future<void> updateResourceWithNotes(int id, String status, String? notes) async {
    try {
      final resource = findResource(id);
      if (resource != null) {
        final updatedResource = resource.copyWith(
          status: status,
          notes: notes,
          updatedAt: DateTime.now().toIso8601String(),
        );
        await _repository.updateResource(updatedResource);
        await loadResources();
        debugPrint('[ResourceVM] Resource updated with notes: ID $id, Status: $status');
      }
    } catch (e) {
      _error = 'Failed to update resource: $e';
      debugPrint('[ResourceVM] Error updating resource: $e');
      notifyListeners();
    }
  }

  /// Delete a resource
  Future<void> deleteResource(int id) async {
    try {
      await _repository.deleteResource(id);
      _resources.removeWhere((r) => r.id == id);
      debugPrint('[ResourceVM] Resource deleted: ID $id');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete resource: $e';
      debugPrint('[ResourceVM] Error deleting resource: $e');
      notifyListeners();
    }
  }

  /// Clear all resources
  Future<void> clearAllResources() async {
    try {
      await _repository.deleteAllResources();
      _resources.clear();
      debugPrint('[ResourceVM] All resources cleared');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear resources: $e';
      debugPrint('[ResourceVM] Error clearing resources: $e');
      notifyListeners();
    }
  }

  /// Get resource counts by status
  Future<Map<String, int>> getResourceCounts() async {
    try {
      return await _repository.getResourceCountsByStatus();
    } catch (e) {
      debugPrint('[ResourceVM] Error getting resource counts: $e');
      return {'pending': 0, 'approved': 0, 'fulfilled': 0, 'rejected': 0};
    }
  }

  /// Find resource by ID
  ResourceModel? findResource(int id) {
    try {
      return _resources.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
