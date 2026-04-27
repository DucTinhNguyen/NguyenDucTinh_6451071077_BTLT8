// lib/utils/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';
import '../models/course.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;
  DatabaseHelper._init();

  Future<Database> get database async {
    _db ??= await _initDB('enrollment.db');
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
          CREATE TABLE students (
            id   INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE courses (
            id   INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE enrollments (
            id        INTEGER PRIMARY KEY AUTOINCREMENT,
            studentId INTEGER NOT NULL,
            courseId  INTEGER NOT NULL,
            UNIQUE(studentId, courseId),
            FOREIGN KEY (studentId) REFERENCES students(id) ON DELETE CASCADE,
            FOREIGN KEY (courseId)  REFERENCES courses(id)  ON DELETE CASCADE
          )''');
        // Seed mẫu
        for (final c in ['Toán cao cấp', 'Lập trình OOP', 'CSDL', 'Mạng máy tính', 'AI']) {
          await db.insert('courses', {'name': c});
        }
      },
    );
  }

  // ── Students ─────────────────────────────────────────────
  Future<int> insertStudent(Student s) async =>
      (await database).insert('students', s.toMap());

  Future<List<Student>> getStudents() async =>
      ((await database).query('students', orderBy: 'name ASC'))
          .then((r) => r.map(Student.fromMap).toList());

  Future<int> deleteStudent(int id) async =>
      (await database).delete('students', where: 'id = ?', whereArgs: [id]);

  // ── Courses ──────────────────────────────────────────────
  Future<int> insertCourse(Course c) async =>
      (await database).insert('courses', c.toMap());

  Future<List<Course>> getCourses() async =>
      ((await database).query('courses', orderBy: 'name ASC'))
          .then((r) => r.map(Course.fromMap).toList());

  Future<int> deleteCourse(int id) async =>
      (await database).delete('courses', where: 'id = ?', whereArgs: [id]);

  // ── Enrollments ──────────────────────────────────────────
  Future<void> enroll(int studentId, int courseId) async {
    final db = await database;
    await db.insert(
      'enrollments',
      {'studentId': studentId, 'courseId': courseId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> unenroll(int studentId, int courseId) async {
    final db = await database;
    await db.delete('enrollments',
        where: 'studentId = ? AND courseId = ?',
        whereArgs: [studentId, courseId]);
  }

  Future<List<Course>> getCoursesForStudent(int studentId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.* FROM courses c
      JOIN enrollments e ON c.id = e.courseId
      WHERE e.studentId = ?
      ORDER BY c.name ASC
    ''', [studentId]);
    return rows.map(Course.fromMap).toList();
  }

  Future<List<Student>> getStudentsForCourse(int courseId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT s.* FROM students s
      JOIN enrollments e ON s.id = e.studentId
      WHERE e.courseId = ?
      ORDER BY s.name ASC
    ''', [courseId]);
    return rows.map(Student.fromMap).toList();
  }

  Future<Set<int>> getEnrolledCourseIds(int studentId) async {
    final db = await database;
    final rows = await db.query('enrollments',
        columns: ['courseId'],
        where: 'studentId = ?',
        whereArgs: [studentId]);
    return rows.map((r) => r['courseId'] as int).toSet();
  }
}
