import 'dart:convert';

/// A single question and answer pair.
class Flashcard {
  const Flashcard({
    required this.id,
    required this.question,
    required this.answer,
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as String,
      question: json['question'] as String,
      answer: json['answer'] as String,
    );
  }

  final String id;
  final String question;
  final String answer;

  Flashcard copyWith({String? question, String? answer}) {
    return Flashcard(
      id: id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'question': question,
        'answer': answer,
      };

  /// Serializes a list of cards to a JSON string.
  static String encodeList(List<Flashcard> cards) {
    return jsonEncode([for (final card in cards) card.toJson()]);
  }

  /// Parses a JSON string produced by [encodeList].
  ///
  /// Entries with missing or invalid fields are skipped. Throws a
  /// [FormatException] if the source is not a JSON list.
  static List<Flashcard> decodeList(String source) {
    final data = jsonDecode(source);
    if (data is! List) {
      throw const FormatException('Expected a list of flashcards.');
    }
    return [
      for (final item in data)
        if (item is Map<String, dynamic> &&
            item['id'] is String &&
            item['question'] is String &&
            item['answer'] is String)
          Flashcard.fromJson(item),
    ];
  }
}
