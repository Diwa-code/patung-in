import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class LocalDatabase {
  LocalDatabase._();

  static Database? _database;
  static Future<Database>? _opening;

  static Future<Database> get instance async {
    if (_database != null) return _database!;
    try {
      _database = await (_opening ??= _open());
      return _database!;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  static Future<void> initializeForTesting() async {
    await closeForTesting();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    _database = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (database) => database.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createSchema,
      ),
    );
  }

  static Future<void> closeForTesting() async {
    await _database?.close();
    _database = null;
    _opening = null;
  }

  static Future<Database> _open() async {
    final isDesktop =
        Platform.isMacOS || Platform.isLinux || Platform.isWindows;
    late final String databasePath;

    if (isDesktop) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final directory = await getApplicationSupportDirectory();
      databasePath = path.join(directory.path, 'patungan_tagihan.db');
    } else {
      databasePath = path.join(await getDatabasesPath(), 'patungan_tagihan.db');
    }

    return openDatabase(
      databasePath,
      version: 1,
      onConfigure: (database) => database.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
    );
  }

  static Future<void> _createSchema(Database database, int version) async {
    await database.execute('''
          CREATE TABLE events (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
    ''');
    await database.execute('''
          CREATE TABLE participants (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            event_id INTEGER NOT NULL,
            name TEXT NOT NULL COLLATE NOCASE,
            is_host INTEGER NOT NULL DEFAULT 0,
            description TEXT NOT NULL,
            FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
            UNIQUE (event_id, name)
          )
    ''');
    await database.execute('''
          CREATE TABLE order_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            event_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            price INTEGER NOT NULL CHECK (price > 0),
            is_private INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE
          )
    ''');
    await database.execute('''
          CREATE TABLE order_item_participants (
            order_item_id INTEGER NOT NULL,
            participant_id INTEGER NOT NULL,
            PRIMARY KEY (order_item_id, participant_id),
            FOREIGN KEY (order_item_id) REFERENCES order_items(id) ON DELETE CASCADE,
            FOREIGN KEY (participant_id) REFERENCES participants(id) ON DELETE CASCADE
          )
    ''');
    await database.execute('''
          CREATE TABLE payments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            event_id INTEGER NOT NULL,
            participant_id INTEGER NOT NULL,
            amount INTEGER NOT NULL CHECK (amount >= 0),
            FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
            FOREIGN KEY (participant_id) REFERENCES participants(id) ON DELETE CASCADE,
            UNIQUE (event_id, participant_id)
          )
    ''');
  }
}
