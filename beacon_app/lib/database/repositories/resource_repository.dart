import '../dao/resource_dao.dart';
import '../models/resource_model.dart';

/// Repository for resource operations
/// Provides business logic layer between ViewModels and DAO
class ResourceRepository {
  final ResourceDao _resourceDao = ResourceDao();

  /// Add a new resource
  Future<int> addResource(ResourceModel resource) async {
    return await _resourceDao.insertResource(resource);
  }

  /// Get all resources
  Future<List<ResourceModel>> getAllResources() async {
    return await _resourceDao.getAllResources();
  }

  /// Get resources by status
  Future<List<ResourceModel>> getResourcesByStatus(String status) async {
    return await _resourceDao.getResourcesByStatus(status);
  }

  /// Get requested resources
  Future<List<ResourceModel>> getRequestedResources() async {
    return await _resourceDao.getRequestedResources();
  }

  /// Get offered resources
  Future<List<ResourceModel>> getOfferedResources() async {
    return await _resourceDao.getOfferedResources();
  }

  /// Get fulfilled resources
  Future<List<ResourceModel>> getFulfilledResources() async {
    return await _resourceDao.getFulfilledResources();
  }

  /// Get resources by type
  Future<List<ResourceModel>> getResourcesByType(String type) async {
    return await _resourceDao.getResourcesByType(type);
  }

  /// Get resources for a specific user
  Future<List<ResourceModel>> getUserResources(int userId) async {
    return await _resourceDao.getResourcesByUser(userId);
  }

  /// Get a specific resource
  Future<ResourceModel?> getResource(int id) async {
    return await _resourceDao.getResource(id);
  }

  /// Update resource status
  Future<void> updateResourceStatus(int id, String status) async {
    await _resourceDao.updateStatus(id, status);
  }

  /// Mark resource as fulfilled
  Future<void> fulfillResource(int id) async {
    await _resourceDao.updateStatus(id, 'fulfilled');
  }

  /// Update resource quantity
  Future<void> updateResourceQuantity(int id, int quantity) async {
    await _resourceDao.updateQuantity(id, quantity);
  }

  /// Update entire resource
  Future<void> updateResource(ResourceModel resource) async {
    await _resourceDao.updateResource(resource);
  }

  /// Delete a resource
  Future<void> deleteResource(int id) async {
    await _resourceDao.deleteResource(id);
  }

  /// Delete resources by status
  Future<void> deleteResourcesByStatus(String status) async {
    await _resourceDao.deleteResourcesByStatus(status);
  }

  /// Delete all resources
  Future<void> deleteAllResources() async {
    await _resourceDao.deleteAllResources();
  }

  /// Get available resources (requested or offered)
  Future<List<ResourceModel>> getAvailableResources() async {
    final requested = await getRequestedResources();
    final offered = await getOfferedResources();
    return [...requested, ...offered];
  }

  /// Get count of resources by status
  Future<Map<String, int>> getResourceCountsByStatus() async {
    final requested = await getRequestedResources();
    final offered = await getOfferedResources();
    final fulfilled = await getFulfilledResources();
    
    return {
      'requested': requested.length,
      'offered': offered.length,
      'fulfilled': fulfilled.length,
    };
  }
}
