// lib/controllers/note_controller.dart
import '../models/note.dart';
import '../utils/database_helper.dart';

class NoteController {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<Note>> fetchAll() => _db.getAllNotes();

  Future<Note?> fetchById(int id) => _db.getNoteById(id);

  Future<bool> addNote(String title, String content) async {
    if (title.trim().isEmpty) return false;
    await _db.insertNote(Note(title: title.trim(), content: content.trim()));
    return true;
  }

  Future<bool> editNote(int id, String title, String content) async {
    if (title.trim().isEmpty) return false;
    await _db.updateNote(
        Note(id: id, title: title.trim(), content: content.trim()));
    return true;
  }

  Future<void> removeNote(int id) => _db.deleteNote(id);
}
