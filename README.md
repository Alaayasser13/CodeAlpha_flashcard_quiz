# FlipLearn

A soft, simple flashcard app built with Flutter. One card at a time: read the question, tap to flip it, check the answer, move on.

## Features

- "FlipLearn" header with a "Ready to learn?" welcome message
- One card in the center: question on the front, answer on the back
- Smooth 3D flip animation (respects the system "reduce motion" setting)
- **Show Answer** button, plus **Previous** and **Next** buttons below the card
- "Card 1 of 10" counter and a progress bar
- **Add Card** button that stays on screen
- Add and edit cards with a simple form (both fields required)
- Delete with a confirmation dialog
- Shuffle the deck, and jump to any card from the "All cards" list
- Cards are saved on the device between launches (`shared_preferences`)
- Ten sample cards on first launch, so you can try it right away
- Pastel light theme, rounded cards and soft shadows
- Works on small and large phones; short screens scroll instead of squeezing the card
- Left and right arrow keys move through the deck on desktop and web

## Run it

This folder holds the Dart code, `pubspec.yaml` and tests. The platform folders (`android/`, `ios/`, `web/` and so on) are not included, so generate them once:

```bash
cd fliplearn
flutter create . --project-name fliplearn --platforms=android,ios,web
flutter pub get
flutter run
```

`flutter create .` only adds missing files. It keeps `lib/`, `test/` and `pubspec.yaml` as they are.

Requires Flutter 3.22 or newer (Dart 3.4+).

## Test it

```bash
flutter analyze
flutter test
```

## Project layout

```
lib/
  main.dart                        Entry point
  theme/app_theme.dart             Pastel colors and theme
  models/flashcard.dart            Flashcard data class and JSON conversion
  data/card_storage.dart           Saving and loading (shared_preferences)
  data/sample_deck.dart            Ten starter cards
  state/deck_controller.dart       Deck and study position (ChangeNotifier)
  screens/study_screen.dart        The main screen
  widgets/app_header.dart          App name, welcome message, shuffle, all cards
  widgets/card_status_bar.dart     "Card 1 of 10", progress, edit and delete
  widgets/card_stage.dart          Current card with a switch animation
  widgets/flip_card.dart           The flipping card
  widgets/study_controls.dart      Show Answer, Previous, Next
  widgets/card_editor_sheet.dart   Add and edit form
  widgets/confirm_delete_dialog.dart  Delete confirmation
  widgets/deck_list_sheet.dart     "All cards" list
  widgets/empty_deck.dart          Empty state
test/
  deck_controller_test.dart        Unit tests for the deck logic
  widget_test.dart                 Tests for flip, navigate, add, edit and delete
```

## How it is organized

State lives in `DeckController`, a `ChangeNotifier` that knows nothing about widgets. `StudyScreen` rebuilds from it with `ListenableBuilder`, so no extra state-management package is needed. Each piece of the screen is its own small widget that takes plain values and callbacks. Saving sits behind the `CardStorage` interface, which tests replace with an in-memory version.
