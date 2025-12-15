import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:math';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;
  
  // Secure storage for encryption key
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  
  static const _encryptionKeyName = 'beacon_db_encryption_key';

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('beacon.db');
    return _database!;
  }

  /// Generates a cryptographically secure 32-byte key encoded as base64
  String _generateSecureKey() {
    final random = Random.secure();
    final values = List<int>.generate(32, (i) => random.nextInt(256));
    return base64Url.encode(values);
  }

  /// Retrieves or creates the database encryption key from secure storage
  Future<String> _getEncryptionKey() async {
    try {
      String? key = await _storage.read(key: _encryptionKeyName);
      
      if (key == null) {
        // Generate a new secure key on first run
        key = _generateSecureKey();
        await _storage.write(key: _encryptionKeyName, value: key);
        print('[DB] Generated new encryption key');
      } else {
        print('[DB] Retrieved existing encryption key');
      }
      
      return key;
    } catch (e) {
      print('[DB] Error accessing secure storage: $e');
      // Fallback: generate a temporary key (not persisted - data will be lost on restart)
      // This should ideally never happen in production
      return _generateSecureKey();
    }
  }

  Future<Database> _initDB(String filePath) async {
    final Directory appDocumentsDir = await getApplicationDocumentsDirectory();
    final String dbPath = join(appDocumentsDir.path, filePath);
    
    // Get the encryption key from secure storage
    final String encryptionKey = await _getEncryptionKey();
    
    try {
      return await openDatabase(
        dbPath,
        password: encryptionKey,  // Enable SQLCipher encryption
        version: 6,
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
        onConfigure: _onConfigure,
      );
    } catch (e) {
      // If opening fails, it might be because an old unencrypted database exists
      // SQLCipher cannot open unencrypted databases with a password
      print('[DB] Failed to open database: $e');
      print('[DB] Attempting to migrate from unencrypted to encrypted database...');
      
      // Check if the database file exists
      final File dbFile = File(dbPath);
      if (await dbFile.exists()) {
        // Delete the old unencrypted database
        await dbFile.delete();
        print('[DB] Deleted old unencrypted database');
        
        // Create a new encrypted database
        return await openDatabase(
          dbPath,
          password: encryptionKey,
          version: 6,
          onCreate: _createDB,
          onUpgrade: _upgradeDB,
          onConfigure: _onConfigure,
        );
      } else {
        // Re-throw if the file doesn't exist (different error)
        rethrow;
      }
    }
  }

  /// Disable foreign key constraints (devices table removed)
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = OFF');
    print('[DB] Foreign key constraints disabled');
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
      print('[DB] Removing foreign key constraints and devices table (v4 -> v5)...');
      
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const integerType = 'INTEGER NOT NULL';
      const textTypeNullable = 'TEXT';
      
      // Backup messages data
      final messages = await db.query('messages');
      
      // Drop and recreate messages table without foreign keys
      await db.execute('DROP TABLE IF EXISTS messages');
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
      
      // Restore messages data
      for (var message in messages) {
        await db.insert('messages', message, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      
      // Drop devices table (no longer needed)
      await db.execute('DROP TABLE IF EXISTS devices');
      
      print('[DB] Removed foreign key constraints and devices table successfully');
    }

    if (oldVersion < 6) {
      print('[DB] Migrating to v6 schema with new tables...');
      
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const integerType = 'INTEGER NOT NULL';
      const textTypeNullable = 'TEXT';
      const integerTypeNullable = 'INTEGER';
      const realTypeNullable = 'REAL';
      
      // Drop old unused tables
      await db.execute('DROP TABLE IF EXISTS messages');
      await db.execute('DROP TABLE IF EXISTS resources');
      await db.execute('DROP TABLE IF EXISTS alerts');
      await db.execute('DROP TABLE IF EXISTS activity_logs');
      await db.execute('DROP TABLE IF EXISTS devices');
      
      // Create new tables
      await db.execute('''
        CREATE TABLE IF NOT EXISTS chat_history (
          id $idType,
          roomId $textType,
          roomName $textType,
          senderName $textType,
          senderPhone $textTypeNullable,
          message $textType,
          messageType $textType,
          isOwnMessage $integerType,
          timestamp $textType,
          synced $integerType DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS saved_resources (
          id $idType,
          roomId $textTypeNullable,
          type $textType,
          category $textType,
          item $textType,
          quantity $integerType,
          description $textTypeNullable,
          urgency $textTypeNullable,
          ownerName $textType,
          ownerPhone $textTypeNullable,
          status $textType DEFAULT 'active',
          timestamp $textType
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS emergency_alerts (
          id $idType,
          alertType $textType,
          message $textType,
          senderName $textType,
          senderPhone $textTypeNullable,
          latitude $realTypeNullable,
          longitude $realTypeNullable,
          roomId $textTypeNullable,
          timestamp $textType,
          acknowledged $integerType DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS rooms_history (
          id $idType,
          roomName $textType,
          hostName $textTypeNullable,
          joinedAt $textType,
          leftAt $textTypeNullable,
          participantCount $integerTypeNullable,
          isFavorite $integerType DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS offline_queue (
          id $idType,
          actionType $textType,
          payload $textType,
          targetRoom $textTypeNullable,
          createdAt $textType,
          sent $integerType DEFAULT 0
        )
      ''');

      print('[DB] Migrated to v6 schema successfully');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const textTypeNullable = 'TEXT';
    const integerTypeNullable = 'INTEGER';
    const realTypeNullable = 'REAL';

    // Core user tables (keep these)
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
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        title $textType,
        message $textType,
        timestamp $textType,
        type $textType,
        isRead $integerType DEFAULT 0
      )
    ''');

    // NEW: Chat history - persist room messages
    await db.execute('''
      CREATE TABLE chat_history (
        id $idType,
        roomId $textType,
        roomName $textType,
        senderName $textType,
        senderPhone $textTypeNullable,
        message $textType,
        messageType $textType,
        isOwnMessage $integerType,
        timestamp $textType,
        synced $integerType DEFAULT 0
      )
    ''');

    // NEW: Saved resources - persist resource offers/requests
    await db.execute('''
      CREATE TABLE saved_resources (
        id $idType,
        roomId $textTypeNullable,
        type $textType,
        category $textType,
        item $textType,
        quantity $integerType,
        description $textTypeNullable,
        urgency $textTypeNullable,
        ownerName $textType,
        ownerPhone $textTypeNullable,
        status $textType DEFAULT 'active',
        timestamp $textType
      )
    ''');

    // NEW: Emergency alerts history
    await db.execute('''
      CREATE TABLE emergency_alerts (
        id $idType,
        alertType $textType,
        message $textType,
        senderName $textType,
        senderPhone $textTypeNullable,
        latitude $realTypeNullable,
        longitude $realTypeNullable,
        roomId $textTypeNullable,
        timestamp $textType,
        acknowledged $integerType DEFAULT 0
      )
    ''');

    // NEW: Rooms history - remember joined rooms
    await db.execute('''
      CREATE TABLE rooms_history (
        id $idType,
        roomName $textType,
        hostName $textTypeNullable,
        joinedAt $textType,
        leftAt $textTypeNullable,
        participantCount $integerTypeNullable,
        isFavorite $integerType DEFAULT 0
      )
    ''');

    // NEW: Offline queue - queue actions when disconnected
    await db.execute('''
      CREATE TABLE offline_queue (
        id $idType,
        actionType $textType,
        payload $textType,
        targetRoom $textTypeNullable,
        createdAt $textType,
        sent $integerType DEFAULT 0
      )
    ''');

    print('[DB] All tables created successfully (v6 schema)');
  }

  Future<bool> isDatabaseInitialized() async {
    try {
      final db = await database;
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('users', 'emergency_contacts', 'notifications', 'chat_history', 'saved_resources', 'emergency_alerts', 'rooms_history', 'offline_queue')"
      );
      
      print('[DB] Tables found: ${result.length}/8');
      
      return result.length >= 3; // At minimum need users, emergency_contacts, notifications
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
