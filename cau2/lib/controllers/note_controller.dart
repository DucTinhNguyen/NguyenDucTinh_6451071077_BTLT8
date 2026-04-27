// lib/controllers/note_controller.dart
import '../models/category.dart';
import '../models/note.dart';
import '../utils/database_helper.dart';

class NoteController {
  final _db = DatabaseHelper.instance;

  Future<List<Category>> getCategories() => _db.getAllCategories();
  Future<List<Note>> getNotes({int? categoryId}) =>
      _db.getNotes(categoryId: categoryId);

  Future<bool> addNote(
      String title, String content, int categoryId) async {
    if (title.trim().isEmpty) return false;
    await _db.insertNote(Note(
        title: title.trim(),
        content: content.trim(),
        categoryId: categoryId));
    return true;
  }

  Future<bool> editNote(
      int id, String title, String content, int categoryId) async {
    if (title.trim().isEmpty) return false;
    await _db.updateNote(Note(
        id: id,
        title: title.trim(),
        content: content.trim(),
        categoryId: categoryId));
    return true;
  }

  Future<void> removeNote(int id) => _db.deleteNote(id);

  Future<bool> addCategory(String name) async {
    if (name.trim().isEmpty) return false;
    final id = await _db.insertCategory(Category(name: name.trim()));
    return id > 0;
  }
}
