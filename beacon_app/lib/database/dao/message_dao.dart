import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../models/message_model.dart';

/// Data Access Object for message operations
/// Handles all database interactions for peer-to-peer messages
class MessageDao {
  final AppDatabase _database = AppDatabase.instance;

  /// Insert a new message into the database
  Future<int> insertMessage(MessageModel message) async {
    final db = await _database.database;
    final id = await db.insert('messages', message.toMap());
    print('[DB-DAO] Message inserted: ID $id, Type: ${message.messageType}');
    return id;
  }

  /// Get all messages from the database
  Future<List<MessageModel>> getMessages() async {
    final db = await _database.database;
    final maps = await db.query('messages', orderBy: 'timestamp DESC');
    print('[DB-DAO] Retrieved ${maps.length} messages');
    return maps.map((map) => MessageModel.fromMap(map)).toList();
  }

  /// Get messages for a specific conversation (between two devices)
  Future<List<MessageModel>> getConversationMessages(
    String deviceId1,
    String deviceId2,
  ) async {
    final db = await _database.database;
    final maps = await db.query(
      'messages',
      where: '(senderDeviceId = ? AND receiverDeviceId = ?) OR '
          '(senderDeviceId = ? AND receiverDeviceId = ?)',
      whereArgs: [deviceId1, deviceId2, deviceId2, deviceId1],
      orderBy: 'timestamp ASC',
    );
    print('[DB-DAO] Retrieved ${maps.length} conversation messages');
    return maps.map((map) => MessageModel.fromMap(map)).toList();
  }

  /// Get broadcast messages (where receiverDeviceId is null)
  Future<List<MessageModel>> getBroadcastMessages() async {
    final db = await _database.database;
    final maps = await db.query(
      'messages',
      where: 'receiverDeviceId IS NULL',
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} broadcast messages');
    return maps.map((map) => MessageModel.fromMap(map)).toList();
  }

  /// Get messages by type
  Future<List<MessageModel>> getMessagesByType(String messageType) async {
    final db = await _database.database;
    final maps = await db.query(
      'messages',
      where: 'messageType = ?',
      whereArgs: [messageType],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} messages of type: $messageType');
    return maps.map((map) => MessageModel.fromMap(map)).toList();
  }

  /// Get messages from a specific sender
  Future<List<MessageModel>> getMessagesFromSender(String senderDeviceId) async {
    final db = await _database.database;
    final maps = await db.query(
      'messages',
      where: 'senderDeviceId = ?',
      whereArgs: [senderDeviceId],
      orderBy: 'timestamp DESC',
    );
    print('[DB-DAO] Retrieved ${maps.length} messages from sender: $senderDeviceId');
    return maps.map((map) => MessageModel.fromMap(map)).toList();
  }

  /// Get undelivered messages
  Future<List<MessageModel>> getUndeliveredMessages() async {
    final db = await _database.database;
    final maps = await db.query(
      'messages',
      where: 'delivered = ?',
      whereArgs: [0],
      orderBy: 'timestamp ASC',
    );
    print('[DB-DAO] Retrieved ${maps.length} undelivered messages');
    return maps.map((map) => MessageModel.fromMap(map)).toList();
  }

  /// Mark a message as delivered
  Future<int> markDelivered(int messageId) async {
    final db = await _database.database;
    final count = await db.update(
      'messages',
      {'delivered': 1},
      where: 'id = ?',
      whereArgs: [messageId],
    );
    print('[DB-DAO] Message marked as delivered: ID $messageId');
    return count;
  }

  /// Mark multiple messages as delivered
  Future<void> markMultipleDelivered(List<int> messageIds) async {
    final db = await _database.database;
    final batch = db.batch();
    
    for (var id in messageIds) {
      batch.update(
        'messages',
        {'delivered': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    
    await batch.commit(noResult: true);
    print('[DB-DAO] ${messageIds.length} messages marked as delivered');
  }

  /// Get a specific message by ID
  Future<MessageModel?> getMessage(int id) async {
    final db = await _database.database;
    final maps = await db.query(
      'messages',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    
    if (maps.isEmpty) {
      print('[DB-DAO] Message not found: ID $id');
      return null;
    }
    
    print('[DB-DAO] Message retrieved: ID $id');
    return MessageModel.fromMap(maps.first);
  }

  /// Delete a message
  Future<int> deleteMessage(int id) async {
    final db = await _database.database;
    final count = await db.delete(
      'messages',
      where: 'id = ?',
      whereArgs: [id],
    );
    print('[DB-DAO] Message deleted: ID $id');
    return count;
  }

  /// Delete all messages from a conversation
  Future<int> deleteConversation(String deviceId1, String deviceId2) async {
    final db = await _database.database;
    final count = await db.delete(
      'messages',
      where: '(senderDeviceId = ? AND receiverDeviceId = ?) OR '
          '(senderDeviceId = ? AND receiverDeviceId = ?)',
      whereArgs: [deviceId1, deviceId2, deviceId2, deviceId1],
    );
    print('[DB-DAO] Conversation deleted: $count messages');
    return count;
  }

  /// Delete all messages
  Future<int> deleteAllMessages() async {
    final db = await _database.database;
    final count = await db.delete('messages');
    print('[DB-DAO] All messages deleted: $count');
    return count;
  }

  /// Update a message
  Future<int> updateMessage(MessageModel message) async {
    final db = await _database.database;
    final count = await db.update(
      'messages',
      message.toMap(),
      where: 'id = ?',
      whereArgs: [message.id],
    );
    print('[DB-DAO] Message updated: ID ${message.id}');
    return count;
  }
}
