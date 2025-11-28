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

  /// Get requested resources
  List<ResourceModel> get requestedResources =>
      _resources.where((r) => r.isRequested).toList();

  /// Get offered resources
  List<ResourceModel> get offeredResources =>
      _resources.where((r) => r.isOffered).toList();

  /// Get fulfilled resources
  List<ResourceModel> get fulfilledResources =>
      _resources.where((r) => r.isFulfilled).toList();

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
    required int quantity,
    required String status,
  }) async {
    try {
      final resource = ResourceModel(
        userId: userId,
        type: type,
        quantity: quantity,
        status: status,
        timestamp: DateTime.now().toIso8601String(),
      );

      final id = await _repository.addResource(resource);
      await loadResources();
      debugPrint('[ResourceVM] Resource added: ID $id, Type: $type');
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
    required int quantity,
  }) async {
    return await addResource(
      userId: userId,
      type: type,
      quantity: quantity,
      status: 'requested',
    );
  }

  /// Offer a resource
  Future<int?> offerResource({
    int? userId,
    required String type,
    required int quantity,
  }) async {
    return await addResource(
      userId: userId,
      type: type,
      quantity: quantity,
      status: 'offered',
    );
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
  Future<void> updateQuantity(int id, int quantity) async {
    try {
      await _repository.updateResourceQuantity(id, quantity);
      await loadResources();
      debugPrint('[ResourceVM] Resource quantity updated: ID $id to $quantity');
    } catch (e) {
      _error = 'Failed to update quantity: $e';
      debugPrint('[ResourceVM] Error updating quantity: $e');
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
      return {'requested': 0, 'offered': 0, 'fulfilled': 0};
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
