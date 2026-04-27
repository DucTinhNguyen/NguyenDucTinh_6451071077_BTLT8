// lib/views/note_form_screen.dart
import 'package:flutter/material.dart';
import '../controllers/note_controller.dart';
import '../models/category.dart';
import '../models/note.dart';

class NoteFormScreen extends StatefulWidget {
  final Note? note;
  const NoteFormScreen({super.key, this.note});
  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;
  final _ctrl = NoteController();
  List<Category> _categories = [];
  Category? _selectedCategory;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.note?.content ?? '');
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final cats = await _ctrl.getCategories();
    setState(() {
      _categories = cats;
      if (widget.note != null) {
        _selectedCategory = cats.firstWhere(
          (c) => c.id == widget.note!.categoryId,
          orElse: () => cats.first,
        );
      } else if (cats.isNotEmpty) {
        _selectedCategory = cats.first;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng chọn danh mục')));
      return;
    }
    setState(() => _saving = true);
    bool ok;
    if (widget.note != null) {
      ok = await _ctrl.editNote(widget.note!.id!, _titleCtrl.text,
          _contentCtrl.text, _selectedCategory!.id!);
    } else {
      ok = await _ctrl.addNote(
          _titleCtrl.text, _contentCtrl.text, _selectedCategory!.id!);
    }
    setState(() => _saving = false);
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note != null ? 'Sửa ghi chú' : 'Thêm ghi chú'),
        backgroundColor: Colors.teal,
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
                      controller: _titleCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Tiêu đề *',
                          border: OutlineInputBorder()),
                      validator: (v) => v!.trim().isEmpty
                          ? 'Nhập tiêu đề'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Category>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                          labelText: 'Danh mục *',
                          border: OutlineInputBorder()),
                      items: _categories
                          .map((c) => DropdownMenuItem(
                              value: c, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedCategory = v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _contentCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Nội dung',
                          border: OutlineInputBorder()),
                      maxLines: 6,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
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
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }
}
