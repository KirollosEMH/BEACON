import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../models/resource_model.dart';

/// Data Access Object for resource operations
/// Handles all database interactions for disaster response resources
class ResourceDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Insert a new resource into the database
  Future<int> insertResource(ResourceModel resource) async {
    final db = await _database.database;
    final id = await db.insert('resources', resource.toMap());
    print('[DB-DAO] Resource inserted: ID $id, Type: ${resource.type}');
    return id;
  }

  /// Get all resources from the database
  Future<List<ResourceModel>> getAllResources() async {
    final db = await _database.database;
    final maps = await db.query('resources', orderBy: 'timestamp DESC');
    print('[DB-DAO] Retrieved ${maps.length} resources');
    return maps.map((map) => ResourceModel.fromMap(map)).toList();
  }

  /// Get resources by status
  Future<List<ResourceModel>> getResourcesByStatus(String status) async {
    final db = await _database.database;
    final maps = await db.query(
      'resources',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} resources with status: $status');
    return maps.map((map) => ResourceModel.fromMap(map)).toList();
  }

  /// Get resources by isOffer flag
  Future<List<ResourceModel>> getResourcesByOfferFlag(bool isOffer) async {
    final db = await _database.database;
    final maps = await db.query(
      'resources',
      where: 'isOffer = ?',
      whereArgs: [isOffer ? 1 : 0],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} ${isOffer ? "offers" : "requests"}');
    return maps.map((map) => ResourceModel.fromMap(map)).toList();
  }

  /// Get user's requests (not offers)
  Future<List<ResourceModel>> getUserRequests(int userId) async {
    final db = await _database.database;
    final maps = await db.query(
      'resources',
      where: 'userId = ? AND isOffer = ?',
      whereArgs: [userId, 0],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} requests for user: $userId');
    return maps.map((map) => ResourceModel.fromMap(map)).toList();
  }

  /// Get user's offers
  Future<List<ResourceModel>> getUserOffers(int userId) async {
    final db = await _database.database;
    final maps = await db.query(
      'resources',
      where: 'userId = ? AND isOffer = ?',
      whereArgs: [userId, 1],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} offers for user: $userId');
    return maps.map((map) => ResourceModel.fromMap(map)).toList();
  }

  /// Get all user's requests and offers combined
  Future<List<ResourceModel>> getUserAllResourceActivity(int userId) async {
    final db = await _database.database;
    final maps = await db.query(
      'resources',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} total resources for user: $userId');
    return maps.map((map) => ResourceModel.fromMap(map)).toList();
  }

  /// Get resources by type
  Future<List<ResourceModel>> getResourcesByType(String type) async {
    final db = await _database.database;
    final maps = await db.query(
      'resources',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} resources of type: $type');
    return maps.map((map) => ResourceModel.fromMap(map)).toList();
  }

  /// Get resources by user ID
  Future<List<ResourceModel>> getResourcesByUser(int userId) async {
    final db = await _database.database;
    final maps = await db.query(
      'resources',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} resources for user: $userId');
    return maps.map((map) => ResourceModel.fromMap(map)).toList();
  }

  /// Get a specific resource by ID
  Future<ResourceModel?> getResource(int id) async {
    final db = await _database.database;
    final maps = await db.query(
      'resources',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    
    if (maps.isEmpty) {
      print('[DB-DAO] Resource not found: ID $id');
      return null;
    }
    
    print('[DB-DAO] Resource retrieved: ID $id');
    return ResourceModel.fromMap(maps.first);
  }

  /// Update resource status
  Future<int> updateStatus(int id, String status) async {
    final db = await _database.database;
    final count = await db.update(
      'resources',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
    print('[DB-DAO] Resource status updated: ID $id to $status');
    return count;
  }

  /// Update resource quantity
  Future<int> updateQuantity(int id, int quantity) async {
    final db = await _database.database;
    final count = await db.update(
      'resources',
      {'quantity': quantity},
      where: 'id = ?',
      whereArgs: [id],
    );
    print('[DB-DAO] Resource quantity updated: ID $id to $quantity');
    return count;
  }

  /// Update entire resource record
  Future<int> updateResource(ResourceModel resource) async {
    final db = await _database.database;
    final count = await db.update(
      'resources',
      resource.toMap(),
      where: 'id = ?',
      whereArgs: [resource.id],
    );
    print('[DB-DAO] Resource updated: ID ${resource.id}');
    return count;
  }

  /// Delete a resource
  Future<int> deleteResource(int id) async {
    final db = await _database.database;
    final count = await db.delete(
      'resources',
      where: 'id = ?',
      whereArgs: [id],
    );
    print('[DB-DAO] Resource deleted: ID $id');
    return count;
  }

  /// Delete resources by status
  Future<int> deleteResourcesByStatus(String status) async {
    final db = await _database.database;
    final count = await db.delete(
      'resources',
      where: 'status = ?',
      whereArgs: [status],
    );
    print('[DB-DAO] Deleted $count resources with status: $status');
    return count;
  }

  /// Delete all resources
  Future<int> deleteAllResources() async {
    final db = await _database.database;
    final count = await db.delete('resources');
    print('[DB-DAO] All resources deleted: $count');
    return count;
  }

  /// Get pending resources
  Future<List<ResourceModel>> getPendingResources() async {
    return await getResourcesByStatus('pending');
  }

  /// Get approved resources
  Future<List<ResourceModel>> getApprovedResources() async {
    return await getResourcesByStatus('approved');
  }

  /// Get fulfilled resources
  Future<List<ResourceModel>> getFulfilledResources() async {
    return await getResourcesByStatus('fulfilled');
  }

  /// Get rejected resources
  Future<List<ResourceModel>> getRejectedResources() async {
    return await getResourcesByStatus('rejected');
  }

  /// Get all requests (not offers)
  Future<List<ResourceModel>> getAllRequests() async {
    return await getResourcesByOfferFlag(false);
  }

  /// Get all offers
  Future<List<ResourceModel>> getAllOffers() async {
    return await getResourcesByOfferFlag(true);
  }
}
