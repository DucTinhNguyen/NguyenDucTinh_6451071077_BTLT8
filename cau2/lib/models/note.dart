// lib/models/note.dart
class Note {
  final int? id;
  final String title;
  final String content;
  final int categoryId;
  final String? categoryName; // JOIN field

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'content': content,
        'categoryId': categoryId,
      };

  factory Note.fromMap(Map<String, dynamic> m) => Note(
        id: m['id'] as int?,
        title: m['title'] as String,
        content: m['content'] as String,
        categoryId: m['categoryId'] as int,
        categoryName: m['categoryName'] as String?,
      );
}
