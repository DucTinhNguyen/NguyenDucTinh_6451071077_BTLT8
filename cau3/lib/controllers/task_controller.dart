// lib/controllers/task_controller.dart
import '../models/task.dart';
import '../utils/database_helper.dart';
import '../utils/file_helper.dart';

class TaskController {
  final _db = DatabaseHelper.instance;

  Future<List<Task>> fetchAll() => _db.getAll();

  Future<void> add(String title) async {
    if (title.trim().isEmpty) return;
    await _db.insert(Task(title: title.trim()));
  }

  Future<void> toggleDone(Task task) async {
    await _db.update(task.copyWith(isDone: !task.isDone));
  }

  Future<void> remove(int id) => _db.delete(id);

  Future<String> exportToJson(List<Task> tasks) =>
      FileHelper.exportTasks(tasks);

  Future<List<Task>> importFromJson() async {
    final tasks = await FileHelper.importTasks();
    await _db.clearAll();
    await _db.insertAll(tasks);
    return _db.getAll();
  }
}
