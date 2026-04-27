// lib/controllers/dictionary_controller.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/word.dart';
import '../utils/database_helper.dart';

class DictionaryController {
  final _db = DatabaseHelper.instance;

  /// Gọi khi app khởi động - seed data nếu cần
  Future<void> initData() async {
    if (await _db.isEmpty()) {
      final jsonStr =
          await rootBundle.loadString('assets/dictionary.json');
      final list = jsonDecode(jsonStr) as List;
      final words = list
          .map((e) => Word.fromJson(e as Map<String, dynamic>))
          .toList();
      await _db.insertAll(words);
    }
  }

  Future<List<Word>> search(String query) => _db.search(query);
}
