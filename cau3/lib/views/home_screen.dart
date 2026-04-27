// lib/views/home_screen.dart
import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import '../models/task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _ctrl = TaskController();
  final _titleCtrl = TextEditingController();
  List<Task> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final tasks = await _ctrl.fetchAll();
    setState(() {
      _tasks = tasks;
      _loading = false;
    });
  }

  Future<void> _addTask() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;
    await _ctrl.add(title);
    _titleCtrl.clear();
    _load();
  }

  Future<void> _export() async {
    try {
      final path = await _ctrl.exportToJson(_tasks);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('✅ Đã xuất file:\n$path'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
        ));
      }
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _import() async {
    try {
      final tasks = await _ctrl.importFromJson();
      setState(() => _tasks = tasks);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('✅ Đã import dữ liệu thành công!'),
          backgroundColor: Colors.blue,
        ));
      }
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('❌ $msg'),
      backgroundColor: Colors.red,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final done = _tasks.where((t) => t.isDone).length;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              '✅ To-do List',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '6451071077',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
              icon: const Icon(Icons.upload_file),
              tooltip: 'Export JSON',
              onPressed: _export),
          IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Import JSON',
              onPressed: _import),
        ],
      ),
      body: Column(
        children: [
          // Progress
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: _tasks.isEmpty ? 0 : done / _tasks.length,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Text('$done/${_tasks.length}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          // Add task input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Thêm công việc mới...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTask,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade700,
                      foregroundColor: Colors.white),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          const Divider(),
          // Task list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                    ? const Center(
                        child: Text('Chưa có công việc nào',
                            style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        itemCount: _tasks.length,
                        itemBuilder: (_, i) {
                          final t = _tasks[i];
                          return CheckboxListTile(
                            value: t.isDone,
                            title: Text(
                              t.title,
                              style: TextStyle(
                                decoration: t.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: t.isDone ? Colors.grey : null,
                              ),
                            ),
                            secondary: IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () async {
                                await _ctrl.remove(t.id!);
                                _load();
                              },
                            ),
                            onChanged: (_) async {
                              await _ctrl.toggleDone(t);
                              _load();
                            },
                            activeColor: Colors.green,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }
}
