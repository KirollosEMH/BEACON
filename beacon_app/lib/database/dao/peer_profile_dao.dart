import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../../models/peer_profile.dart';

class PeerProfileDao {
  static final PeerProfileDao instance = PeerProfileDao._();
  PeerProfileDao._();

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> upsert(PeerProfile profile) async {
    final db = await _db;
    await db.insert('peers', profile.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    print('[PeerProfileDao] Upserted peer ${profile.deviceId}');
  }

  Future<PeerProfile?> getById(String deviceId) async {
    final db = await _db;
    final rows = await db.query('peers', where: 'deviceId = ?', whereArgs: [deviceId]);
    if (rows.isEmpty) return null;
    return PeerProfile.fromMap(rows.first);
  }

  Future<List<PeerProfile>> getAll() async {
    final db = await _db;
    final rows = await db.query('peers', orderBy: 'lastSeen DESC');
    return rows.map(PeerProfile.fromMap).toList();
  }
}