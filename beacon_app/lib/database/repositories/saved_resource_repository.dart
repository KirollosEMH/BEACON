import '../dao/saved_resource_dao.dart';
import '../models/saved_resource_model.dart';

class SavedResourceRepository {
  final SavedResourceDao _dao = SavedResourceDao();

  /// Save a new resource
  Future<int> saveResource(SavedResourceModel resource) async {
    return await _dao.insert(resource);
  }

  /// Get all resources
  Future<List<SavedResourceModel>> getAllResources() async {
    return await _dao.getAll();
  }

  /// Get offers only
  Future<List<SavedResourceModel>> getOffers() async {
    return await _dao.getByType('offer');
  }

  /// Get requests only
  Future<List<SavedResourceModel>> getRequests() async {
    return await _dao.getByType('request');
  }

  /// Get resources for a specific room
  Future<List<SavedResourceModel>> getResourcesForRoom(String roomId) async {
    return await _dao.getByRoom(roomId);
  }

  /// Get active resources
  Future<List<SavedResourceModel>> getActiveResources() async {
    return await _dao.getActiveResources();
  }

  /// Get critical resources (high urgency)
  Future<List<SavedResourceModel>> getCriticalResources() async {
    return await _dao.getByUrgency('Critical');
  }

  /// Mark resource as fulfilled
  Future<int> markAsFulfilled(int id) async {
    return await _dao.updateStatus(id, 'fulfilled');
  }

  /// Mark resource as expired
  Future<int> markAsExpired(int id) async {
    return await _dao.updateStatus(id, 'expired');
  }

  /// Delete a resource
  Future<int> deleteResource(int id) async {
    return await _dao.delete(id);
  }

  /// Delete all resources for a room
  Future<int> deleteRoomResources(String roomId) async {
    return await _dao.deleteByRoom(roomId);
  }

  /// Delete all resources
  Future<int> deleteAllResources() async {
    return await _dao.deleteAll();
  }
}
