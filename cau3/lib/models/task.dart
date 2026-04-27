// lib/models/task.dart
class Task {
  final int? id;
  final String title;
  final bool isDone;

  Task({this.id, required this.title, this.isDone = false});

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'isDone': isDone ? 1 : 0,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
      };

  factory Task.fromMap(Map<String, dynamic> m) => Task(
        id: m['id'] as int?,
        title: m['title'] as String,
        isDone: (m['isDone'] as int) == 1,
      );

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as int?,
        title: j['title'] as String,
        isDone: j['isDone'] as bool? ?? false,
      );

  Task copyWith({int? id, String? title, bool? isDone}) => Task(
        id: id ?? this.id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
      );
}
