// lib/views/students_tab.dart
import 'package:flutter/material.dart';
import '../controllers/enrollment_controller.dart';
import '../models/student.dart';
import 'enrollment_screen.dart';

class StudentsTab extends StatefulWidget {
  const StudentsTab({super.key});
  @override
  State<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<StudentsTab>
    with AutomaticKeepAliveClientMixin {
  final _ctrl = EnrollmentController();
  final _nameCtrl = TextEditingController();
  List<Student> _students = [];
  bool _loading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _ctrl.getStudents();
    setState(() {
      _students = list;
      _loading = false;
    });
  }

  Future<void> _add() async {
    final ok = await _ctrl.addStudent(_nameCtrl.text);
    if (ok) {
      _nameCtrl.clear();
      _load();
    }
  }

  Future<void> _delete(Student s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa sinh viên'),
        content: Text('Xóa "${s.name}" và tất cả đăng ký môn?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      await _ctrl.removeStudent(s.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tên sinh viên',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _add,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white),
                child: const Text('Thêm'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'Tổng: ${_students.length} sinh viên',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ),
        const Divider(),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _students.isEmpty
                  ? const Center(
                      child: Text('Chưa có sinh viên',
                          style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: _students.length,
                      itemBuilder: (_, i) {
                        final s = _students[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green.shade100,
                            child: Text(
                              s.name.isNotEmpty
                                  ? s.name[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(s.name),
                          subtitle: FutureBuilder<List>(
                            future: _ctrl.getCoursesForStudent(s.id!),
                            builder: (ctx, snap) {
                              if (!snap.hasData) return const SizedBox();
                              final count = snap.data!.length;
                              return Text(
                                count == 0
                                    ? 'Chưa đăng ký môn nào'
                                    : 'Đã đăng ký $count môn',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: count == 0
                                        ? Colors.orange
                                        : Colors.green),
                              );
                            },
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.assignment,
                                    color: Colors.blue),
                                tooltip: 'Đăng ký môn',
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EnrollmentScreen(student: s),
                                    ),
                                  );
                                  setState(() {}); // refresh subtitle
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () => _delete(s),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }
}
