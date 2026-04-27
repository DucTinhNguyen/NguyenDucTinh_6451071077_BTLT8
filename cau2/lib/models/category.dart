// lib/models/category.dart
class Category {
  final int? id;
  final String name;

  Category({this.id, required this.name});

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
      };

  factory Category.fromMap(Map<String, dynamic> m) =>
      Category(id: m['id'] as int?, name: m['name'] as String);

  @override
  String toString() => name;
}
