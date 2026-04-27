// lib/utils/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;
  DatabaseHelper._init();

  Future<Database> get database async {
    _db ??= await _initDB('expenses.db');
    return _db!;
  }

  Future<Database> _initDB(String name) async {
    final path = join(await getDatabasesPath(), name);
    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE categories (
            id   INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )''');
        await db.execute('''
          CREATE TABLE expenses (
            id         INTEGER PRIMARY KEY AUTOINCREMENT,
            amount     REAL NOT NULL,
            note       TEXT NOT NULL,
            categoryId INTEGER NOT NULL,
            FOREIGN KEY (categoryId) REFERENCES categories(id)
          )''');
        for (final n in ['Ăn uống', 'Đi lại', 'Mua sắm', 'Giải trí', 'Khác']) {
          await db.insert('categories', {'name': n});
        }
      },
    );
  }

  // Categories
  Future<List<ExpenseCategory>> getCategories() async =>
      ((await database).query('categories', orderBy: 'name ASC'))
          .then((r) => r.map(ExpenseCategory.fromMap).toList());

  Future<int> insertCategory(ExpenseCategory c) async =>
      (await database).insert('categories', c.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore);

  // Expenses
  Future<List<Expense>> getExpenses() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT e.*, c.name AS categoryName
      FROM expenses e JOIN categories c ON e.categoryId = c.id
      ORDER BY e.id DESC
    ''');
    return rows.map(Expense.fromMap).toList();
  }

  Future<int> insertExpense(Expense e) async =>
      (await database).insert('expenses', e.toMap());

  Future<int> updateExpense(Expense e) async => (await database)
      .update('expenses', e.toMap(), where: 'id = ?', whereArgs: [e.id]);

  Future<int> deleteExpense(int id) async =>
      (await database).delete('expenses', where: 'id = ?', whereArgs: [id]);

  Future<List<Map<String, dynamic>>> getTotalByCategory() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT c.name, SUM(e.amount) AS total
      FROM expenses e JOIN categories c ON e.categoryId = c.id
      GROUP BY c.id ORDER BY total DESC
    ''');
  }
}
