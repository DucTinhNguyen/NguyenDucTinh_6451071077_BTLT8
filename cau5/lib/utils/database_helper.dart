// lib/utils/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/word.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;
  DatabaseHelper._init();

  Future<Database> get database async {
    _db ??= await _initDB('dictionary.db');
    return _db!;
  }

  Future<Database> _initDB(String name) async {
    final path = join(await getDatabasesPath(), name);
    return await openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE dictionary (
          id      INTEGER PRIMARY KEY AUTOINCREMENT,
          word    TEXT NOT NULL,
          meaning TEXT NOT NULL
        )
      ''');
      await db.execute(
          'CREATE INDEX idx_word ON dictionary(word COLLATE NOCASE)');
    });
  }

  Future<bool> isEmpty() async {
    final db = await database;
    final count =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM dictionary'));
    return (count ?? 0) == 0;
  }

  Future<void> insertAll(List<Word> words) async {
    final db = await database;
    final batch = db.batch();
    for (final w in words) {
      batch.insert('dictionary', w.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Word>> search(String query) async {
    if (query.trim().isEmpty) return [];
    final db = await database;
    final rows = await db.query(
      'dictionary',
      where: 'word LIKE ?',
      whereArgs: ['${query.trim()}%'],
      orderBy: 'word ASC',
      limit: 50,
    );
    return rows.map(Word.fromMap).toList();
  }
}
