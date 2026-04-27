// lib/utils/file_helper.dart
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/task.dart';

class FileHelper {
  static Future<String> get _backupPath async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/tasks_backup.json';
  }

  static Future<String> exportTasks(List<Task> tasks) async {
    final path = await _backupPath;
    final file = File(path);
    final json = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await file.writeAsString(json);
    return path;
  }

  static Future<List<Task>> importTasks() async {
    final path = await _backupPath;
    final file = File(path);
    if (!await file.exists()) {
      throw Exception('Chưa có file backup tại:\n$path');
    }
    final json = await file.readAsString();
    final list = jsonDecode(json) as List;
    return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<bool> backupExists() async {
    final path = await _backupPath;
    return File(path).exists();
  }
}
