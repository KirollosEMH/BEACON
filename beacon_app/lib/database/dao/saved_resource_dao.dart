import '../app_database.dart';
import '../models/saved_resource_model.dart';

class SavedResourceDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Insert a new resource
  Future<int> insert(SavedResourceModel resource) async {
    final db = await _database.database;
    final id = await db.insert('saved_resources', resource.toMap());
    return id;
  }

  /// Get all resources
  Future<List<SavedResourceModel>> getAll() async {
    final db = await _database.database;
    final maps = await db.query('saved_resources', orderBy: 'timestamp DESC');
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  /// Get resources by type (offer/request)
  Future<List<SavedResourceModel>> getByType(String type) async {
    final db = await _database.database;
    final maps = await db.query(
      'saved_resources',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  /// Get resources by room
  Future<List<SavedResourceModel>> getByRoom(String roomId) async {
    final db = await _database.database;
    final maps = await db.query(
      'saved_resources',
      where: 'roomId = ?',
      whereArgs: [roomId],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  /// Get active resources (not fulfilled/expired)
  Future<List<SavedResourceModel>> getActiveResources() async {
    final db = await _database.database;
    final maps = await db.query(
      'saved_resources',
      where: 'status = ?',
      whereArgs: ['active'],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  /// Get resources by urgency
  Future<List<SavedResourceModel>> getByUrgency(String urgency) async {
    final db = await _database.database;
    final maps = await db.query(
      'saved_resources',
      where: 'urgency = ? AND status = ?',
      whereArgs: [urgency, 'active'],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => SavedResourceModel.fromMap(map)).toList();
  }

  /// Update resource status
  Future<int> updateStatus(int id, String status) async {
    final db = await _database.database;
    return await db.update(
      'saved_resources',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete a resource
  Future<int> delete(int id) async {
    final db = await _database.database;
    return await db.delete(
      'saved_resources',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete all resources for a room
  Future<int> deleteByRoom(String roomId) async {
    final db = await _database.database;
    return await db.delete(
      'saved_resources',
      where: 'roomId = ?',
      whereArgs: [roomId],
    );
  }

  /// Delete all resources
  Future<int> deleteAll() async {
    final db = await _database.database;
    return await db.delete('saved_resources');
  }
}
