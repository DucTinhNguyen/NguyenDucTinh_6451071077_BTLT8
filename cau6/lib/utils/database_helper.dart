// lib/utils/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/image_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;
  DatabaseHelper._init();

  Future<Database> get database async {
    _db ??= await _initDB('images.db');
    return _db!;
  }

  Future<Database> _initDB(String name) async {
    final path = join(await getDatabasesPath(), name);
    return await openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE images (
          id   INTEGER PRIMARY KEY AUTOINCREMENT,
          path TEXT NOT NULL
        )
      ''');
    });
  }

  Future<int> insertImage(String path) async =>
      (await database).insert('images', {'path': path});

  Future<List<ImageItem>> getAll() async =>
      ((await database).query('images', orderBy: 'id DESC'))
          .then((r) => r.map(ImageItem.fromMap).toList());

  Future<int> delete(int id) async =>
      (await database).delete('images', where: 'id = ?', whereArgs: [id]);
}
