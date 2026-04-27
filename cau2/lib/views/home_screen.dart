// lib/views/home_screen.dart
import 'package:flutter/material.dart';
import '../controllers/note_controller.dart';
import '../models/category.dart';
import '../models/note.dart';
import 'note_form_screen.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _ctrl = NoteController();
  List<Note> _notes = [];
  List<Category> _categories = [];
  Category? _selectedCategory;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final cats = await _ctrl.getCategories();
    final notes = await _ctrl.getNotes(categoryId: _selectedCategory?.id);
    setState(() {
      _categories = cats;
      _notes = notes;
      _loading = false;
    });
  }

  void _openForm({Note? note}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteFormScreen(note: note)),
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
                '📂 Ghi chú có danh mục',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '6451071077',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            tooltip: 'Quản lý danh mục',
            onPressed: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CategoryScreen()));
              _load();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter bar
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              children: [
                _filterChip(null, 'Tất cả'),
                ..._categories.map((c) => _filterChip(c, c.name)),
              ],
            ),
          ),
          const Divider(height: 1),
          // Note list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _notes.isEmpty
                    ? const Center(
                        child: Text('Không có ghi chú',
                            style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        itemCount: _notes.length,
                        itemBuilder: (_, i) {
                          final note = _notes[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            child: ListTile(
                              title: Text(note.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(note.content,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  Chip(
                                    label: Text(note.categoryName ?? '',
                                        style:
                                            const TextStyle(fontSize: 11)),
                                    backgroundColor:
                                        Colors.teal.shade50,
                                    padding: EdgeInsets.zero,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () async {
                                  await _ctrl.removeNote(note.id!);
                                  _load();
                                },
                              ),
                              onTap: () => _openForm(note: note),
                              isThreeLine: true,
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _filterChip(Category? cat, String label) {
    final selected = _selectedCategory?.id == cat?.id;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label, style: TextStyle(fontSize: 12)),
        selected: selected,
        onSelected: (_) {
          setState(() => _selectedCategory = cat);
          _load();
        },
        selectedColor: Colors.teal.shade100,
      ),
    );
  }
}
