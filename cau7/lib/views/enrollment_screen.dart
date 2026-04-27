// lib/views/enrollment_screen.dart
import 'package:flutter/material.dart';
import '../controllers/enrollment_controller.dart';
import '../models/course.dart';
import '../models/student.dart';

class EnrollmentScreen extends StatefulWidget {
  final Student student;
  const EnrollmentScreen({super.key, required this.student});

  @override
  State<EnrollmentScreen> createState() => _EnrollmentScreenState();
}

class _EnrollmentScreenState extends State<EnrollmentScreen> {
  final _ctrl = EnrollmentController();
  List<Course> _allCourses = [];
  Set<int> _enrolledIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final courses = await _ctrl.getCourses();
    final enrolled = await _ctrl.getEnrolledCourseIds(widget.student.id!);
    setState(() {
      _allCourses = courses;
      _enrolledIds = enrolled;
      _loading = false;
    });
  }

  Future<void> _toggle(Course course) async {
    final isEnrolled = _enrolledIds.contains(course.id);
    if (isEnrolled) {
      await _ctrl.unenroll(widget.student.id!, course.id!);
      setState(() => _enrolledIds.remove(course.id));
    } else {
      await _ctrl.enroll(widget.student.id!, course.id!);
      setState(() => _enrolledIds.add(course.id!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Đăng ký môn - ${widget.student.name}'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: Colors.green.shade50,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.green.shade200,
                        child: Text(
                          widget.student.name[0].toUpperCase(),
                          style: TextStyle(
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.student.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16),
                          ),
                          Text(
                            'Đã đăng ký ${_enrolledIds.length}/${_allCourses.length} môn',
                            style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: _allCourses.isEmpty
                      ? const Center(
                          child: Text('Chưa có môn học nào trong hệ thống',
                              style: TextStyle(color: Colors.grey)))
                      : ListView.builder(
                          itemCount: _allCourses.length,
                          itemBuilder: (_, i) {
                            final c = _allCourses[i];
                            final isEnrolled =
                                _enrolledIds.contains(c.id);
                            return CheckboxListTile(
                              value: isEnrolled,
                              title: Text(c.name),
                              secondary: Icon(
                                Icons.book,
                                color: isEnrolled
                                    ? Colors.green
                                    : Colors.grey,
                              ),
                              subtitle: Text(
                                isEnrolled ? 'Đã đăng ký' : 'Chưa đăng ký',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isEnrolled
                                      ? Colors.green
                                      : Colors.grey,
                                ),
                              ),
                              activeColor: Colors.green,
                              onChanged: (_) => _toggle(c),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check),
                      label: const Text('Xác nhận'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 14)),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
