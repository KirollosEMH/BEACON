import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../../models/chat_room.dart';

class ChatRoomDao {
  static final ChatRoomDao instance = ChatRoomDao._();
  ChatRoomDao._();

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(ChatRoom room) async {
    final db = await _db;
    await db.insert('chat_rooms', room.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    print('[ChatRoomDao] Inserted room ${room.id}');
  }

  Future<ChatRoom?> getById(String id) async {
    final db = await _db;
    final rows = await db.query('chat_rooms', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return ChatRoom.fromMap(rows.first);
  }

  Future<List<ChatRoom>> getAllActive() async {
    final db = await _db;
    final rows = await db.query('chat_rooms', where: 'status = ?', whereArgs: ['active'], orderBy: 'createdAt DESC');
    return rows.map(ChatRoom.fromMap).toList();
  }

  Future<void> updateStatus(String id, RoomStatus status) async {
    final db = await _db;
    await db.update('chat_rooms', {'status': status.name}, where: 'id = ?', whereArgs: [id]);
    print('[ChatRoomDao] Updated status for $id -> ${status.name}');
  }
}