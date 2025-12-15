import 'package:sqflite_sqlcipher/sqflite.dart';
import '../app_database.dart';
import '../models/user_model.dart';

class UserDao {
  final AppDatabase _database = AppDatabase.instance;

  Future<int> insertUser(UserModel user) async {
    final db = await _database.database;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> getUser() async {
    final db = await _database.database;
    final maps = await db.query('users', limit: 1);
    
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<int> updateUser(UserModel user) async {
    final db = await _database.database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await _database.database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertEmergencyContact(EmergencyContactModel contact) async {
    final db = await _database.database;
    return await db.insert('emergency_contacts', contact.toMap());
  }

  Future<List<EmergencyContactModel>> getEmergencyContacts(int userId) async {
    final db = await _database.database;
    final maps = await db.query(
      'emergency_contacts',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'displayOrder ASC',
    );
    
    return maps.map((map) => EmergencyContactModel.fromMap(map)).toList();
  }

  Future<int> updateEmergencyContact(EmergencyContactModel contact) async {
    final db = await _database.database;
    return await db.update(
      'emergency_contacts',
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  Future<int> deleteEmergencyContact(int id) async {
    final db = await _database.database;
    return await db.delete(
      'emergency_contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateEmergencyContactsOrder(List<EmergencyContactModel> contacts) async {
    final db = await _database.database;
    final batch = db.batch();
    
    for (var i = 0; i < contacts.length; i++) {
      batch.update(
        'emergency_contacts',
        {'displayOrder': i},
        where: 'id = ?',
        whereArgs: [contacts[i].id],
      );
    }
    
    await batch.commit(noResult: true);
  }
}
