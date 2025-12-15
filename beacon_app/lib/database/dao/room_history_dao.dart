import '../app_database.dart';
import '../models/room_history_model.dart';

class RoomHistoryDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Insert a new room history entry
  Future<int> insert(RoomHistoryModel room) async {
    final db = await _database.database;
    final id = await db.insert('rooms_history', room.toMap());
    return id;
  }

  /// Get all room history
  Future<List<RoomHistoryModel>> getAll() async {
    final db = await _database.database;
    final maps = await db.query('rooms_history', orderBy: 'joinedAt DESC');
    return maps.map((map) => RoomHistoryModel.fromMap(map)).toList();
  }

  /// Get favorite rooms
  Future<List<RoomHistoryModel>> getFavorites() async {
    final db = await _database.database;
    final maps = await db.query(
      'rooms_history',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'joinedAt DESC',
    );
    return maps.map((map) => RoomHistoryModel.fromMap(map)).toList();
  }

  /// Get recent rooms (last 7 days)
  Future<List<RoomHistoryModel>> getRecent() async {
    final db = await _database.database;
    final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String();
    final maps = await db.query(
      'rooms_history',
      where: 'joinedAt > ?',
      whereArgs: [oneWeekAgo],
      orderBy: 'joinedAt DESC',
    );
    return maps.map((map) => RoomHistoryModel.fromMap(map)).toList();
  }

  /// Update room left time
  Future<int> updateLeftAt(int id, {int? participantCount}) async {
    final db = await _database.database;
    final updates = <String, dynamic>{
      'leftAt': DateTime.now().toIso8601String(),
    };
    if (participantCount != null) {
      updates['participantCount'] = participantCount;
    }
    return await db.update(
      'rooms_history',
      updates,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Toggle favorite status
  Future<int> toggleFavorite(int id, bool isFavorite) async {
    final db = await _database.database;
    return await db.update(
      'rooms_history',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete a room history entry
  Future<int> delete(int id) async {
    final db = await _database.database;
    return await db.delete(
      'rooms_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete all room history
  Future<int> deleteAll() async {
    final db = await _database.database;
    return await db.delete('rooms_history');
  }

  /// Get room by ID
  Future<RoomHistoryModel?> getById(int id) async {
    final db = await _database.database;
    final maps = await db.query(
      'rooms_history',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return RoomHistoryModel.fromMap(maps.first);
  }
}
