// lib/models/expense_category.dart
class ExpenseCategory {
  final int? id;
  final String name;

  ExpenseCategory({this.id, required this.name});

  Map<String, dynamic> toMap() => {if (id != null) 'id': id, 'name': name};
  factory ExpenseCategory.fromMap(Map<String, dynamic> m) =>
      ExpenseCategory(id: m['id'], name: m['name']);

  @override
  String toString() => name;
}
