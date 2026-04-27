// lib/models/expense.dart
class Expense {
  final int? id;
  final double amount;
  final String note;
  final int categoryId;
  final String? categoryName;

  Expense({
    this.id,
    required this.amount,
    required this.note,
    required this.categoryId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'amount': amount,
        'note': note,
        'categoryId': categoryId,
      };

  factory Expense.fromMap(Map<String, dynamic> m) => Expense(
        id: m['id'],
        amount: (m['amount'] as num).toDouble(),
        note: m['note'] as String,
        categoryId: m['categoryId'] as int,
        categoryName: m['categoryName'] as String?,
      );
}
