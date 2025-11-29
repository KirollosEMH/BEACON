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

  /// Get pending resources
  Future<List<ResourceModel>> getPendingResources() async {
    return await _resourceDao.getPendingResources();
  }

  /// Get approved resources
  Future<List<ResourceModel>> getApprovedResources() async {
    return await _resourceDao.getApprovedResources();
  }

  /// Get fulfilled resources
  Future<List<ResourceModel>> getFulfilledResources() async {
    return await _resourceDao.getFulfilledResources();
  }

  /// Get rejected resources
  Future<List<ResourceModel>> getRejectedResources() async {
    return await _resourceDao.getRejectedResources();
  }

  /// Get all requests (not offers)
  Future<List<ResourceModel>> getAllRequests() async {
    return await _resourceDao.getAllRequests();
  }

  /// Get all offers
  Future<List<ResourceModel>> getAllOffers() async {
    return await _resourceDao.getAllOffers();
  }

  /// Get user's requests (not offers)
  Future<List<ResourceModel>> getUserRequests(int userId) async {
    return await _resourceDao.getUserRequests(userId);
  }

  /// Get user's offers
  Future<List<ResourceModel>> getUserOffers(int userId) async {
    return await _resourceDao.getUserOffers(userId);
  }

  /// Get all user's resource activity (requests and offers)
  Future<List<ResourceModel>> getUserAllActivity(int userId) async {
    return await _resourceDao.getUserAllResourceActivity(userId);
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

  /// Get available resources (both requests and offers)
  Future<List<ResourceModel>> getAvailableResources() async {
    return await getAllResources();
  }

  /// Get count of resources by status
  Future<Map<String, int>> getResourceCountsByStatus() async {
    final pending = await getPendingResources();
    final approved = await getApprovedResources();
    final fulfilled = await getFulfilledResources();
    final rejected = await getRejectedResources();
    
    return {
      'pending': pending.length,
      'approved': approved.length,
      'fulfilled': fulfilled.length,
      'rejected': rejected.length,
    };
  }
}
