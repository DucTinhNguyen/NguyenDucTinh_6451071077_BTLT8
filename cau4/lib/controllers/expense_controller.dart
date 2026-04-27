// lib/controllers/expense_controller.dart
import '../models/expense.dart';
import '../models/expense_category.dart';
import '../utils/database_helper.dart';

class ExpenseController {
  final _db = DatabaseHelper.instance;

  Future<List<ExpenseCategory>> getCategories() => _db.getCategories();
  Future<List<Expense>> getExpenses() => _db.getExpenses();
  Future<List<Map<String, dynamic>>> getTotals() => _db.getTotalByCategory();

  Future<bool> addExpense(
      double amount, String note, int categoryId) async {
    if (amount <= 0) return false;
    await _db.insertExpense(
        Expense(amount: amount, note: note.trim(), categoryId: categoryId));
    return true;
  }

  Future<bool> editExpense(
      int id, double amount, String note, int categoryId) async {
    if (amount <= 0) return false;
    await _db.updateExpense(Expense(
        id: id,
        amount: amount,
        note: note.trim(),
        categoryId: categoryId));
    return true;
  }

  Future<void> remove(int id) => _db.deleteExpense(id);

  Future<bool> addCategory(String name) async {
    if (name.trim().isEmpty) return false;
    final id = await _db.insertCategory(ExpenseCategory(name: name.trim()));
    return id > 0;
  }
}
