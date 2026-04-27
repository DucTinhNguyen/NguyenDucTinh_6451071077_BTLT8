// lib/views/home_screen.dart
import 'package:flutter/material.dart';
import '../controllers/expense_controller.dart';
import '../models/expense.dart';
import '../utils/formatter.dart';
import 'expense_form_screen.dart';
import 'summary_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _ctrl = ExpenseController();
  List<Expense> _expenses = [];
  double _total = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final expenses = await _ctrl.getExpenses();
    setState(() {
      _expenses = expenses;
      _total = expenses.fold(0, (sum, e) => sum + e.amount);
      _loading = false;
    });
  }

  void _openForm({Expense? expense}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => ExpenseFormScreen(expense: expense)),
    );
    if (result == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              '💰 Quản lý chi tiêu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '6451071077',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Thống kê',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SummaryScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Total card
          Card(
            margin: const EdgeInsets.all(12),
            color: Colors.purple.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tổng chi tiêu:',
                      style: TextStyle(fontSize: 16)),
                  Text(
                    Formatter.currency(_total),
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple.shade700),
                  ),
                ],
              ),
            ),
          ),
          // List
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _expenses.isEmpty
                    ? const Center(
                        child: Text('Chưa có khoản chi tiêu nào',
                            style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        itemCount: _expenses.length,
                        itemBuilder: (_, i) {
                          final e = _expenses[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.purple.shade100,
                                child: const Icon(Icons.receipt_long,
                                    color: Colors.purple, size: 20),
                              ),
                              title: Text(
                                e.note.isEmpty ? '(Không có ghi chú)' : e.note,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(e.categoryName ?? ''),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    Formatter.currency(e.amount),
                                    style: TextStyle(
                                        color: Colors.purple.shade700,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red, size: 20),
                                    onPressed: () async {
                                      await _ctrl.remove(e.id!);
                                      _load();
                                    },
                                  ),
                                ],
                              ),
                              onTap: () => _openForm(expense: e),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
