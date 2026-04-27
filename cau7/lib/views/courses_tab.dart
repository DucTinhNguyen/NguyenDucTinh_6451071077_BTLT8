// lib/views/courses_tab.dart
import 'package:flutter/material.dart';
import '../controllers/enrollment_controller.dart';
import '../models/course.dart';
import '../models/student.dart';

class CoursesTab extends StatefulWidget {
  const CoursesTab({super.key});
  @override
  State<CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends State<CoursesTab>
    with AutomaticKeepAliveClientMixin {
  final _ctrl = EnrollmentController();
  final _nameCtrl = TextEditingController();
  List<Course> _courses = [];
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
    final list = await _ctrl.getCourses();
    setState(() {
      _courses = list;
      _loading = false;
    });
  }

  Future<void> _add() async {
    final ok = await _ctrl.addCourse(_nameCtrl.text);
    if (ok) {
      _nameCtrl.clear();
      _load();
    }
  }

  void _showStudents(Course c) async {
    final students = await _ctrl.getStudentsForCourse(c.id!);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('📚 ${c.name}'),
        content: SizedBox(
          width: double.maxFinite,
          child: students.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('Chưa có sinh viên đăng ký môn này.'),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: students.length,
                  itemBuilder: (_, i) {
                    final s = students[i] as Student;
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.green.shade100,
                        child: Text(
                          s.name[0].toUpperCase(),
                          style: TextStyle(
                              color: Colors.green.shade700, fontSize: 12),
                        ),
                      ),
                      title: Text(s.name),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng')),
        ],
      ),
    );
  }

  Future<void> _delete(Course c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa môn học'),
        content: Text('Xóa môn "${c.name}" và tất cả đăng ký liên quan?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  const Text('Xóa', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      await _ctrl.removeCourse(c.id!);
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
                    labelText: 'Tên môn học',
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
            'Tổng: ${_courses.length} môn học',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ),
        const Divider(),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _courses.isEmpty
                  ? const Center(
                      child: Text('Chưa có môn học',
                          style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: _courses.length,
                      itemBuilder: (_, i) {
                        final c = _courses[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Icon(Icons.book,
                                color: Colors.blue.shade700, size: 20),
                          ),
                          title: Text(c.name),
                          subtitle: FutureBuilder<List<Student>>(
                            future: _ctrl.getStudentsForCourse(c.id!),
                            builder: (ctx, snap) {
                              if (!snap.hasData) return const SizedBox();
                              final count = snap.data!.length;
                              return Text(
                                '$count sinh viên đăng ký',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: count == 0
                                        ? Colors.grey
                                        : Colors.blue),
                              );
                            },
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.people,
                                    color: Colors.blue),
                                tooltip: 'Xem sinh viên',
                                onPressed: () => _showStudents(c),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () => _delete(c),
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
