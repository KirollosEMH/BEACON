import '../dao/chat_history_dao.dart';
import '../models/chat_history_model.dart';

class ChatHistoryRepository {
  final ChatHistoryDao _dao = ChatHistoryDao();

  /// Save a chat message
  Future<int> saveMessage(ChatHistoryModel message) async {
    return await _dao.insert(message);
  }

  /// Get messages for a specific room
  Future<List<ChatHistoryModel>> getMessagesForRoom(String roomId) async {
    return await _dao.getMessagesByRoom(roomId);
  }

  /// Get all messages
  Future<List<ChatHistoryModel>> getAllMessages() async {
    return await _dao.getAllMessages();
  }

  /// Get recent messages
  Future<List<ChatHistoryModel>> getRecentMessages({int limit = 50}) async {
    return await _dao.getRecentMessages(limit: limit);
  }

  /// Get room summaries with message counts
  Future<List<Map<String, dynamic>>> getRoomSummaries() async {
    return await _dao.getRoomSummaries();
  }

  /// Delete messages for a room
  Future<int> deleteRoomMessages(String roomId) async {
    return await _dao.deleteByRoom(roomId);
  }

  /// Delete all messages
  Future<int> deleteAllMessages() async {
    return await _dao.deleteAll();
  }

  /// Get unsynced messages for cloud backup
  Future<List<ChatHistoryModel>> getUnsyncedMessages() async {
    return await _dao.getUnsyncedMessages();
  }

  /// Mark messages as synced
  Future<int> markAsSynced(List<int> ids) async {
    return await _dao.markAsSynced(ids);
  }
}
