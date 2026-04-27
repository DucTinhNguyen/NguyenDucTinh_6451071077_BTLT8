// lib/models/word.dart
class Word {
  final int? id;
  final String word;
  final String meaning;

  Word({this.id, required this.word, required this.meaning});

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'word': word,
        'meaning': meaning,
      };

  factory Word.fromMap(Map<String, dynamic> m) =>
      Word(id: m['id'], word: m['word'], meaning: m['meaning']);

  factory Word.fromJson(Map<String, dynamic> j) =>
      Word(word: j['word'] as String, meaning: j['meaning'] as String);
}
