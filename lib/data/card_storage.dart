import 'package:shared_preferences/shared_preferences.dart';

import '../models/flashcard.dart';

/// Where the deck is saved between launches.
abstract class CardStorage {
  /// Returns the saved deck, or `null` if nothing has been saved yet.
  /// An empty list means the user deliberately deleted every card.
  Future<List<Flashcard>?> load();

  Future<void> save(List<Flashcard> cards);
}
/// Saves the deck as JSON using the platform's key-value store.
class SharedPrefsCardStorage implements CardStorage {
  static const _key = 'fliplearn.cards.v1';

  @override
  Future<List<Flashcard>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return Flashcard.decodeList(raw);
    } on FormatException {
      // Corrupted data: fall back to the starter deck instead of crashing.
      return null;
    }
  }
  @override
  Future<void> save(List<Flashcard> cards) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, Flashcard.encodeList(cards));
  }
}

/// In-memory storage, used by tests.
class MemoryCardStorage implements CardStorage {
  MemoryCardStorage([List<Flashcard>? initial])
      : stored = initial == null ? null : List.of(initial);

  List<Flashcard>? stored;

  @override
  Future<List<Flashcard>?> load() async => stored == null ? null : List.of(stored!);

  @override
  Future<void> save(List<Flashcard> cards) async {
    stored = List.of(cards);
  }
}
