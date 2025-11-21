import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('beacon.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final Directory appDocumentsDir = await getApplicationDocumentsDirectory();
    final String dbPath = join(appDocumentsDir.path, filePath);
    
    return await openDatabase(
      dbPath,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const integerType = 'INTEGER NOT NULL';
      const textTypeNullable = 'TEXT';
      const integerTypeNullable = 'INTEGER';

      await db.execute('''
        CREATE TABLE IF NOT EXISTS devices (
          deviceId TEXT PRIMARY KEY,
          deviceName $textType,
          lastSeen $textType,
          signalStrength $integerType,
          status $textType
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS messages (
          id $idType,
          senderDeviceId $textType,
          receiverDeviceId $textTypeNullable,
          message $textType,
          timestamp $textType,
          messageType $textType,
          delivered $integerType
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS resources (
          id $idType,
          userId $integerTypeNullable,
          type $textType,
          quantity $integerType,
          status $textType,
          timestamp $textType
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS alerts (
          id $idType,
          alertType $textType,
          message $textType,
          senderDeviceId $textType,
          timestamp $textType,
          priority $integerType
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS activity_logs (
          id $idType,
          eventType $textType,
          description $textType,
          timestamp $textType
        )
      ''');

      print('[DB] Upgraded database from version $oldVersion to $newVersion');
    }

    if (oldVersion < 3) {
      const textType = 'TEXT NOT NULL';
      const integerType = 'INTEGER NOT NULL';

      await db.execute('''
        CREATE TABLE IF NOT EXISTS notifications (
          id TEXT PRIMARY KEY,
          title $textType,
          message $textType,
          timestamp $textType,
          type $textType,
          isRead $integerType DEFAULT 0
        )
      ''');

      print('[DB] Notifications table created in upgrade to version 3');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const textTypeNullable = 'TEXT';
    const integerTypeNullable = 'INTEGER';

    await db.execute('''
      CREATE TABLE users (
        id $idType,
        name $textType,
        bloodType $textType,
        primaryPhone $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE emergency_contacts (
        id $idType,
        userId $integerType,
        name $textType,
        phone $textType,
        displayOrder $integerType,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE devices (
        deviceId TEXT PRIMARY KEY,
        deviceName $textType,
        lastSeen $textType,
        signalStrength $integerType,
        status $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE messages (
        id $idType,
        senderDeviceId $textType,
        receiverDeviceId $textTypeNullable,
        message $textType,
        timestamp $textType,
        messageType $textType,
        delivered $integerType
      )
    ''');

    await db.execute('''
      CREATE TABLE resources (
        id $idType,
        userId $integerTypeNullable,
        type $textType,
        quantity $integerType,
        status $textType,
        timestamp $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE alerts (
        id $idType,
        alertType $textType,
        message $textType,
        senderDeviceId $textType,
        timestamp $textType,
        priority $integerType
      )
    ''');

    await db.execute('''
      CREATE TABLE activity_logs (
        id $idType,
        eventType $textType,
        description $textType,
        timestamp $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        title $textType,
        message $textType,
        timestamp $textType,
        type $textType,
        isRead $integerType DEFAULT 0
      )
    ''');

    print('[DB] All tables created successfully');
  }

  Future<bool> isDatabaseInitialized() async {
    try {
      final db = await database;
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('users', 'emergency_contacts', 'devices', 'messages', 'resources', 'alerts', 'activity_logs', 'notifications')"
      );
      return result.length == 8;
    } catch (e) {
      return false;
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
