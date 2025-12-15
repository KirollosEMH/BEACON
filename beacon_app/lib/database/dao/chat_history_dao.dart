import '../app_database.dart';
import '../models/chat_history_model.dart';

class ChatHistoryDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Insert a new chat message
  Future<int> insert(ChatHistoryModel message) async {
    final db = await _database.database;
    final id = await db.insert('chat_history', message.toMap());
    return id;
  }

  /// Get all messages for a specific room
  Future<List<ChatHistoryModel>> getMessagesByRoom(String roomId) async {
    final db = await _database.database;
    final maps = await db.query(
      'chat_history',
      where: 'roomId = ?',
      whereArgs: [roomId],
      orderBy: 'timestamp ASC',
    );
    return maps.map((map) => ChatHistoryModel.fromMap(map)).toList();
  }

  /// Get all messages (all rooms)
  Future<List<ChatHistoryModel>> getAllMessages() async {
    final db = await _database.database;
    final maps = await db.query('chat_history', orderBy: 'timestamp DESC');
    return maps.map((map) => ChatHistoryModel.fromMap(map)).toList();
  }

  /// Get recent messages across all rooms (for dashboard)
  Future<List<ChatHistoryModel>> getRecentMessages({int limit = 50}) async {
    final db = await _database.database;
    final maps = await db.query(
      'chat_history',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map((map) => ChatHistoryModel.fromMap(map)).toList();
  }

  /// Get unique room IDs with message count
  Future<List<Map<String, dynamic>>> getRoomSummaries() async {
    final db = await _database.database;
    final result = await db.rawQuery('''
      SELECT roomId, roomName, COUNT(*) as messageCount, MAX(timestamp) as lastMessage
      FROM chat_history
      GROUP BY roomId
      ORDER BY lastMessage DESC
    ''');
    return result;
  }

  /// Delete all messages for a room
  Future<int> deleteByRoom(String roomId) async {
    final db = await _database.database;
    return await db.delete(
      'chat_history',
      where: 'roomId = ?',
      whereArgs: [roomId],
    );
  }

  /// Delete all messages
  Future<int> deleteAll() async {
    final db = await _database.database;
    return await db.delete('chat_history');
  }

  /// Mark messages as synced
  Future<int> markAsSynced(List<int> ids) async {
    if (ids.isEmpty) return 0;
    final db = await _database.database;
    return await db.update(
      'chat_history',
      {'synced': 1},
      where: 'id IN (${ids.join(',')})',
    );
  }

  /// Get unsynced messages
  Future<List<ChatHistoryModel>> getUnsyncedMessages() async {
    final db = await _database.database;
    final maps = await db.query(
      'chat_history',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'timestamp ASC',
    );
    return maps.map((map) => ChatHistoryModel.fromMap(map)).toList();
  }
}
