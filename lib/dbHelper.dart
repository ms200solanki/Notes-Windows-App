import 'dart:io';
import 'package:notes/main.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class dbHelper {
  static Database? _database;

  /// Create / open database
  static Future<Database> createdb() async {
    // 🟢 Initialize FFI only for desktop
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    // 🟢 Get database path
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, "notebook.db");

    print("📂 Database path: $path");

    // 🟢 Create or open DB
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE user (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, time TEXT)',
        );
        print("✅ Table created successfully!");
      },
    );

    print("✅ Database opened successfully!");
    return _database!;
  }

  /// Insert data
  static Future<bool> adddata(String name) async
  {
    if (_database == null) {
      await createdb(); // ensure DB open
    }

    final now = DateTime.now();
    final formattedTime = DateFormat('yyyy-MM-dd – hh:mm:ss a').format(now);

    final insert = {
      'name': name,
      'time': formattedTime,
    };

    await _database!.insert('user', insert);
    print("✅ Data inserted: $insert");
    return true;
  }

  /// Delete by id
  static Future<void> delete(int id) async
  {
    if (_database == null) {
      await createdb();
    }
    await _database!.delete('user', where: 'id = ?', whereArgs: [id]);
    print("🗑️ Deleted record id: $id");
  }

  /// Update record
  static Future<void> update(String name, int id) async
  {
    if (_database == null) {
      await createdb();
    }

    final now = DateTime.now();
    final formattedTime = DateFormat('yyyy-MM-dd – hh:mm:ss a').format(now);

    final updateValues = {'name': name, 'time': formattedTime};
    await _database!.update('user', updateValues, where: 'id = ?', whereArgs: [id]);
    print("✏️ Updated record id: $id");

  }
}
