// lib/views/expense_form_screen.dart
import 'package:flutter/material.dart';
import '../controllers/expense_controller.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseFormScreen extends StatefulWidget {
  final Expense? expense;
  const ExpenseFormScreen({super.key, this.expense});
  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _ctrl = ExpenseController();
  List<ExpenseCategory> _categories = [];
  ExpenseCategory? _selectedCat;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      _amountCtrl.text = widget.expense!.amount.toStringAsFixed(0);
      _noteCtrl.text = widget.expense!.note;
    }
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final cats = await _ctrl.getCategories();
    setState(() {
      _categories = cats;
      if (widget.expense != null) {
        _selectedCat = cats.firstWhere(
          (c) => c.id == widget.expense!.categoryId,
          orElse: () => cats.first,
        );
      } else if (cats.isNotEmpty) {
        _selectedCat = cats.first;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _selectedCat == null) return;
    setState(() => _saving = true);
    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    bool ok;
    if (widget.expense != null) {
      ok = await _ctrl.editExpense(
          widget.expense!.id!, amount, _noteCtrl.text, _selectedCat!.id!);
    } else {
      ok = await _ctrl.addExpense(amount, _noteCtrl.text, _selectedCat!.id!);
    }
    setState(() => _saving = false);
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.expense != null ? 'Sửa chi tiêu' : 'Thêm chi tiêu'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: _categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Số tiền (VNĐ) *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Nhập số tiền';
                        final n = double.tryParse(v);
                        if (n == null || n <= 0) return 'Số tiền không hợp lệ';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ExpenseCategory>(
                      value: _selectedCat,
                      decoration: const InputDecoration(
                          labelText: 'Danh mục *',
                          border: OutlineInputBorder()),
                      items: _categories
                          .map((c) => DropdownMenuItem(
                              value: c, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCat = v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Ghi chú',
                          border: OutlineInputBorder()),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            padding:
                                const EdgeInsets.symmetric(vertical: 14)),
                        child: _saving
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Lưu'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }
}
