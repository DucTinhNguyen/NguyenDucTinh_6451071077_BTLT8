// lib/utils/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category.dart';
import '../models/note.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes_category.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final path = join(await getDatabasesPath(), fileName);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id   INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');
    await db.execute('''
      CREATE TABLE notes (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        title      TEXT NOT NULL,
        content    TEXT NOT NULL,
        categoryId INTEGER NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories(id) ON DELETE CASCADE
      )
    ''');
    // Seed default categories
    for (final name in ['Cá nhân', 'Công việc', 'Học tập', 'Khác']) {
      await db.insert('categories', {'name': name});
    }
  }

  // ── CATEGORIES ──────────────────────────────────────────
  Future<int> insertCategory(Category c) async {
    final db = await database;
    return await db.insert('categories', c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Category>> getAllCategories() async {
    final db = await database;
    return (await db.query('categories', orderBy: 'name ASC'))
        .map(Category.fromMap)
        .toList();
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ── NOTES ────────────────────────────────────────────────
  Future<int> insertNote(Note note) async {
    final db = await database;
    return await db.insert('notes', note.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Note>> getNotes({int? categoryId}) async {
    final db = await database;
    final where = categoryId != null ? 'n.categoryId = ?' : null;
    final args = categoryId != null ? [categoryId] : null;
    final maps = await db.rawQuery('''
      SELECT n.*, c.name AS categoryName
      FROM notes n
      JOIN categories c ON n.categoryId = c.id
      ${where != null ? 'WHERE $where' : ''}
      ORDER BY n.id DESC
    ''', args);
    return maps.map(Note.fromMap).toList();
  }

  Future<int> updateNote(Note note) async {
    final db = await database;
    return await db.update('notes', note.toMap(),
        where: 'id = ?', whereArgs: [note.id]);
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
