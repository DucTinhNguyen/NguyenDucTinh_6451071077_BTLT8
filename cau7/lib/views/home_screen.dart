// lib/views/home_screen.dart
import 'package:flutter/material.dart';
import 'students_tab.dart';
import 'courses_tab.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                '🎓 Quản lý Sinh viên - Môn học',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '6451071077',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.people), text: 'Sinh viên'),
              Tab(icon: Icon(Icons.book), text: 'Môn học'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            StudentsTab(),
            CoursesTab(),
          ],
        ),
      ),
    );
  }
}
