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
      version: 5,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
      onConfigure: _onConfigure,
      password: 'BEACON_SECURE_2024_KEY',
    );
  }

  /// Enable foreign key constraints
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
    print('[DB] Foreign key constraints enabled');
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

    if (oldVersion < 4) {
      print('[DB] Adding foreign key constraints (v3 -> v4)...');
      
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const integerType = 'INTEGER NOT NULL';
      const textTypeNullable = 'TEXT';

      // Backup existing data
      final messages = await db.query('messages');
      final resources = await db.query('resources');
      final alerts = await db.query('alerts');

      // Drop old tables
      await db.execute('DROP TABLE IF EXISTS messages');
      await db.execute('DROP TABLE IF EXISTS resources');
      await db.execute('DROP TABLE IF EXISTS alerts');

      // Recreate tables with foreign keys
      await db.execute('''
        CREATE TABLE messages (
          id $idType,
          senderDeviceId $textType,
          receiverDeviceId $textTypeNullable,
          message $textType,
          timestamp $textType,
          messageType $textType,
          delivered $integerType,
          FOREIGN KEY (senderDeviceId) REFERENCES devices (deviceId) ON DELETE CASCADE,
          FOREIGN KEY (receiverDeviceId) REFERENCES devices (deviceId) ON DELETE SET NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE resources (
          id $idType,
          userId $integerType,
          type $textType,
          quantity $integerType,
          status $textType,
          timestamp $textType,
          FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE alerts (
          id $idType,
          alertType $textType,
          message $textType,
          senderDeviceId $textType,
          timestamp $textType,
          priority $integerType,
          FOREIGN KEY (senderDeviceId) REFERENCES devices (deviceId) ON DELETE CASCADE
        )
      ''');

      // Restore data (skip records that violate FK constraints)
      for (var message in messages) {
        try {
          await db.insert('messages', message, conflictAlgorithm: ConflictAlgorithm.ignore);
        } catch (e) {
          print('[DB] Skipped message ${message['id']} - FK constraint violation');
        }
      }

      for (var resource in resources) {
        try {
          await db.insert('resources', resource, conflictAlgorithm: ConflictAlgorithm.ignore);
        } catch (e) {
          print('[DB] Skipped resource ${resource['id']} - FK constraint violation');
        }
      }

      for (var alert in alerts) {
        try {
          await db.insert('alerts', alert, conflictAlgorithm: ConflictAlgorithm.ignore);
        } catch (e) {
          print('[DB] Skipped alert ${alert['id']} - FK constraint violation');
        }
      }

      print('[DB] Foreign key constraints added successfully');
    }

    if (oldVersion < 5) {
      print('[DB] Upgrading resources table with new fields (v4 -> v5)...');
      
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const integerType = 'INTEGER NOT NULL';
      const textTypeNullable = 'TEXT';
      const integerTypeNullable = 'INTEGER';

      // Backup existing data
      final resources = await db.query('resources');

      // Drop old table
      await db.execute('DROP TABLE IF EXISTS resources');

      // Recreate table with new schema
      await db.execute('''
        CREATE TABLE resources (
          id $idType,
          userId $integerTypeNullable,
          type $textType,
          itemName $textType,
          quantity $textTypeNullable,
          description $textTypeNullable,
          status $textType,
          timestamp $textType,
          updatedAt $textTypeNullable,
          isOffer $integerType DEFAULT 0,
          responderId $textTypeNullable,
          notes $textTypeNullable,
          FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');

      // Migrate old data with default values for new fields
      for (var resource in resources) {
        try {
          await db.insert('resources', {
            'id': resource['id'],
            'userId': resource['userId'],
            'type': resource['type'],
            'itemName': resource['type'] ?? 'Unknown Item',
            'quantity': resource['quantity']?.toString(),
            'description': null,
            'status': resource['status'],
            'timestamp': resource['timestamp'],
            'updatedAt': null,
            'isOffer': 0,
            'responderId': null,
            'notes': null,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        } catch (e) {
          print('[DB] Skipped resource ${resource['id']} - migration error: $e');
        }
      }

      print('[DB] Resources table upgraded successfully');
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
        delivered $integerType,
        FOREIGN KEY (senderDeviceId) REFERENCES devices (deviceId) ON DELETE CASCADE,
        FOREIGN KEY (receiverDeviceId) REFERENCES devices (deviceId) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE resources (
        id $idType,
        userId $integerTypeNullable,
        type $textType,
        itemName $textType,
        quantity $textTypeNullable,
        description $textTypeNullable,
        status $textType,
        timestamp $textType,
        updatedAt $textTypeNullable,
        isOffer $integerType DEFAULT 0,
        responderId $textTypeNullable,
        notes $textTypeNullable,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE alerts (
        id $idType,
        alertType $textType,
        message $textType,
        senderDeviceId $textType,
        timestamp $textType,
        priority $integerType,
        FOREIGN KEY (senderDeviceId) REFERENCES devices (deviceId) ON DELETE CASCADE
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
      
      final foreignKeys = await db.rawQuery('PRAGMA foreign_keys');
      final fkEnabled = foreignKeys.isNotEmpty && foreignKeys.first['foreign_keys'] == 1;
      
      print('[DB] Tables found: ${result.length}/8');
      print('[DB] Foreign keys enabled: $fkEnabled');
      
      return result.length == 8 && fkEnabled;
    } catch (e) {
      print('[DB] Error checking database initialization: $e');
      return false;
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
