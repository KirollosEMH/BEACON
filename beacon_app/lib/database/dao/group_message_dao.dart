import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../../models/group_message.dart';

class GroupMessageDao {
  static final GroupMessageDao instance = GroupMessageDao._();
  GroupMessageDao._();

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(GroupMessage message) async {
    final db = await _db;
    await db.insert('group_messages', message.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    print('[GroupMessageDao] Inserted message ${message.id} status=${message.status.name}');
  }

  Future<void> updateStatus(String id, GroupMessageStatus status) async {
    final db = await _db;
    await db.update('group_messages', {'status': status.name}, where: 'id = ?', whereArgs: [id]);
    print('[GroupMessageDao] Updated message $id -> ${status.name}');
  }

  Future<List<GroupMessage>> getByRoom(String roomId) async {
    final db = await _db;
    final rows = await db.query('group_messages', where: 'roomId = ?', whereArgs: [roomId], orderBy: 'timestamp ASC');
    return rows.map(GroupMessage.fromMap).toList();
  }
}