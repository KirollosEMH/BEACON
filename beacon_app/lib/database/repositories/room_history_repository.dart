import '../dao/room_history_dao.dart';
import '../models/room_history_model.dart';

class RoomHistoryRepository {
  final RoomHistoryDao _dao = RoomHistoryDao();

  /// Save a new room entry (when joining a room)
  Future<int> saveRoomJoin(RoomHistoryModel room) async {
    return await _dao.insert(room);
  }

  /// Get all room history
  Future<List<RoomHistoryModel>> getAllRooms() async {
    return await _dao.getAll();
  }

  /// Get favorite rooms
  Future<List<RoomHistoryModel>> getFavoriteRooms() async {
    return await _dao.getFavorites();
  }

  /// Get recent rooms (last 7 days)
  Future<List<RoomHistoryModel>> getRecentRooms() async {
    return await _dao.getRecent();
  }

  /// Update when leaving a room
  Future<int> recordRoomLeave(int id, {int? participantCount}) async {
    return await _dao.updateLeftAt(id, participantCount: participantCount);
  }

  /// Toggle favorite status
  Future<int> toggleFavorite(int id, bool isFavorite) async {
    return await _dao.toggleFavorite(id, isFavorite);
  }

  /// Delete a room from history
  Future<int> deleteRoom(int id) async {
    return await _dao.delete(id);
  }

  /// Clear all room history
  Future<int> clearAllHistory() async {
    return await _dao.deleteAll();
  }

  /// Get room by ID
  Future<RoomHistoryModel?> getRoomById(int id) async {
    return await _dao.getById(id);
  }
}
