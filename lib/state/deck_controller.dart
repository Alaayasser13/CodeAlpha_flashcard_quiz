import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/card_storage.dart';
import '../data/sample_deck.dart';
import '../models/flashcard.dart';

/// Holds the deck and the study position, and saves every change.
///
/// Widgets listen to it (for example with [ListenableBuilder]) and call its
/// methods in response to taps. It has no dependency on widgets, so it is
/// easy to unit test.
class DeckController extends ChangeNotifier {
  DeckController({required CardStorage storage, Random? random})
      : _storage = storage,
        _random = random ?? Random();

  final CardStorage _storage;
  final Random _random;

  static int _idCounter = 0;

  List<Flashcard> _cards = [];
  int _index = 0;
  bool _revealed = false;

  List<Flashcard> get cards => List.unmodifiable(_cards);
  int get length => _cards.length;
  bool get isEmpty => _cards.isEmpty;
  int get index => _index;

  /// Whether the answer side of the current card is showing.
  bool get isRevealed => _revealed;

  /// The card being studied, or `null` when the deck is empty.
  Flashcard? get current => _cards.isEmpty ? null : _cards[_index];

  /// Previous and Next only make sense with more than one card.
  bool get canNavigate => _cards.length > 1;

  /// Loads the saved deck, or creates the starter deck on first launch.
  Future<void> init() async {
    final stored = await _storage.load();
    if (stored == null) {
      _cards = [
        for (final sample in sampleDeck)
          Flashcard(
            id: _newId(),
            question: sample.question,
            answer: sample.answer,
          ),
      ];
      _save();
    } else {
      _cards = List.of(stored);
    }
    _index = 0;
    _revealed = false;
    notifyListeners();
  }

  void toggleReveal() {
    if (isEmpty) return;
    _revealed = !_revealed;
    notifyListeners();
  }

  /// Moves to the next card, wrapping to the first after the last.
  void next() => _move(1);

  /// Moves to the previous card, wrapping to the last before the first.
  void previous() => _move(-1);

  /// Shows the card at [position]. Does nothing if it is out of range or
  /// already showing.
  void jumpTo(int position) {
    if (position < 0 || position >= _cards.length || position == _index) {
      return;
    }
    _index = position;
    _revealed = false;
    notifyListeners();
  }

  /// Adds a card to the end of the deck and shows it.
  /// Blank questions or answers are ignored.
  void add(String question, String answer) {
    final q = question.trim();
    final a = answer.trim();
    if (q.isEmpty || a.isEmpty) return;
    _cards.add(Flashcard(id: _newId(), question: q, answer: a));
    _index = _cards.length - 1;
    _revealed = false;
    _save();
    notifyListeners();
  }

  /// Replaces the text of the card with [id].
  void update(String id, String question, String answer) {
    final q = question.trim();
    final a = answer.trim();
    final position = _cards.indexWhere((card) => card.id == id);
    if (position < 0 || q.isEmpty || a.isEmpty) return;
    _cards[position] = _cards[position].copyWith(question: q, answer: a);
    _save();
    notifyListeners();
  }

  /// Removes the card with [id] and keeps the study position valid.
  void delete(String id) {
    final position = _cards.indexWhere((card) => card.id == id);
    if (position < 0) return;
    final deletedCurrent = position == _index;
    _cards.removeAt(position);
    if (position < _index) _index--;
    if (_index >= _cards.length) _index = max(0, _cards.length - 1);
    if (deletedCurrent) _revealed = false;
    _save();
    notifyListeners();
  }

  void shuffle() {
    if (!canNavigate) return;
    _cards.shuffle(_random);
    _index = 0;
    _revealed = false;
    _save();
    notifyListeners();
  }

  void _move(int delta) {
    if (!canNavigate) return;
    // Dart's % operator never returns a negative number here, so -1 from the
    // first card lands on the last one.
    _index = (_index + delta) % _cards.length;
    _revealed = false;
    notifyListeners();
  }

  String _newId() => '${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';

  void _save() {
    unawaited(
      _storage.save(List.of(_cards)).catchError((Object error) {
        debugPrint('Could not save flashcards: $error');
      }),
    );
  }
}
