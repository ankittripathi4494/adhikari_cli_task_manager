import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

// Factory Class -> 
class DatabaseHelper {
  static Database? _db; // single private object which shares memory

  Database get db {
    if (_db != null) return _db!;
    _db = _initDb();
    return _db!;
  }

  Database _initDb() {
    // Current directory mein database file banegi
    final dbPath = p.join(Directory.current.path, 'adhikari_tasks.db');
    print(dbPath.toString());
    final database = sqlite3.open(dbPath);

    // Table Create karo agar nahi hai
    database.execute('''
      CREATE TABLE IF NOT EXISTS tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject TEXT NOT NULL,
        topic TEXT NOT NULL,
        status TEXT DEFAULT 'Pending',
        revision_count INTEGER DEFAULT 0,
        last_studied INTEGER DEFAULT 0, -- Storing as Timestamp (Epoch)
        priority INTEGER DEFAULT 2
      );
    ''');
    
    return database;
  }


}