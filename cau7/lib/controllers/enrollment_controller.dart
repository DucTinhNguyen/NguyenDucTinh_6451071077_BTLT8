// lib/controllers/enrollment_controller.dart
import '../models/student.dart';
import '../models/course.dart';
import '../utils/database_helper.dart';

class EnrollmentController {
  final _db = DatabaseHelper.instance;

  Future<List<Student>> getStudents() => _db.getStudents();
  Future<List<Course>> getCourses() => _db.getCourses();
  Future<List<Course>> getCoursesForStudent(int studentId) =>
      _db.getCoursesForStudent(studentId);
  Future<List<Student>> getStudentsForCourse(int courseId) =>
      _db.getStudentsForCourse(courseId);
  Future<Set<int>> getEnrolledCourseIds(int studentId) =>
      _db.getEnrolledCourseIds(studentId);

  Future<bool> addStudent(String name) async {
    if (name.trim().isEmpty) return false;
    await _db.insertStudent(Student(name: name.trim()));
    return true;
  }

  Future<bool> addCourse(String name) async {
    if (name.trim().isEmpty) return false;
    await _db.insertCourse(Course(name: name.trim()));
    return true;
  }

  Future<void> enroll(int studentId, int courseId) =>
      _db.enroll(studentId, courseId);

  Future<void> unenroll(int studentId, int courseId) =>
      _db.unenroll(studentId, courseId);

  Future<void> removeStudent(int id) => _db.deleteStudent(id);
  Future<void> removeCourse(int id) => _db.deleteCourse(id);
}
