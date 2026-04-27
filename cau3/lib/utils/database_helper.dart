// lib/utils/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    _database ??= await _initDB('tasks.db');
    return _database!;
  }

  Future<Database> _initDB(String name) async {
    final path = join(await getDatabasesPath(), name);
    return await openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE tasks (
          id     INTEGER PRIMARY KEY AUTOINCREMENT,
          title  TEXT NOT NULL,
          isDone INTEGER NOT NULL DEFAULT 0
        )
      ''');
    });
  }

  Future<int> insert(Task t) async =>
      (await database).insert('tasks', t.toMap());

  Future<List<Task>> getAll() async =>
      ((await database).query('tasks', orderBy: 'id DESC'))
          .then((rows) => rows.map(Task.fromMap).toList());

  Future<int> update(Task t) async => (await database)
      .update('tasks', t.toMap(), where: 'id = ?', whereArgs: [t.id]);

  Future<int> delete(int id) async =>
      (await database).delete('tasks', where: 'id = ?', whereArgs: [id]);

  Future<void> clearAll() async =>
      (await database).delete('tasks');

  Future<void> insertAll(List<Task> tasks) async {
    final db = await database;
    final batch = db.batch();
    for (final t in tasks) {
      batch.insert('tasks', {'title': t.title, 'isDone': t.isDone ? 1 : 0});
    }
    await batch.commit(noResult: true);
  }
}
