import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/deck_controller.dart';
import '../widgets/app_header.dart';
import '../widgets/card_editor_sheet.dart';
import '../widgets/card_stage.dart';
import '../widgets/card_status_bar.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/deck_list_sheet.dart';
import '../widgets/empty_deck.dart';
import '../widgets/study_controls.dart';

/// The main screen: header, the current card, and the study controls.
class StudyScreen extends StatelessWidget {
  const StudyScreen({super.key, required this.controller});

  final DeckController controller;

  /// Below this height the card gets a fixed size and the page scrolls,
  /// instead of squeezing the card too small.
  static const _compactHeight = 700.0;
  static const _compactCardHeight = 260.0;

  /// Space at the bottom so the floating Add Card button never covers content.
  static const _fabClearance = 88.0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: CallbackShortcuts(
              // Arrow keys move through the deck on desktop and web.
              bindings: {
                const SingleActivator(LogicalKeyboardKey.arrowRight):
                    controller.next,
                const SingleActivator(LogicalKeyboardKey.arrowLeft):
                    controller.previous,
              },
              child: Focus(
                autofocus: true,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: LayoutBuilder(
                      builder: (context, constraints) =>
                          _body(context, constraints.maxHeight),
                    ),
                  ),
                ),
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addCard(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Card'),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }

  Widget _body(BuildContext context, double availableHeight) {
    final compact = availableHeight < _compactHeight;
    final card = controller.current;

    // The card fills the free space, or has a fixed height when compact.
    Widget slot(Widget child, {double compactHeight = _compactCardHeight}) {
      return compact
          ? SizedBox(height: compactHeight, child: child)
          : Expanded(child: child);
    }

    final column = Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeader(
            onShuffle: controller.canNavigate ? () => _shuffle(context) : null,
            onShowAll: controller.isEmpty
                ? null
                : () => showDeckList(context, controller),
          ),
          const SizedBox(height: 20),
          if (card == null)
            slot(EmptyDeck(onAdd: () => _addCard(context)), compactHeight: 320)
          else ...[
            CardStatusBar(
              position: controller.index,
              total: controller.length,
              onEdit: () => _editCard(context),
              onDelete: () => _deleteCard(context),
            ),
            const SizedBox(height: 12),
            slot(
              CardStage(
                card: card,
                revealed: controller.isRevealed,
                onTap: controller.toggleReveal,
              ),
            ),
            const SizedBox(height: 16),
            StudyControls(
              revealed: controller.isRevealed,
              canNavigate: controller.canNavigate,
              onToggleReveal: controller.toggleReveal,
              onPrevious: controller.previous,
              onNext: controller.next,
            ),
          ],
          const SizedBox(height: _fabClearance),
        ],
      ),
    );

    return compact ? SingleChildScrollView(child: column) : column;
  }

  Future<void> _addCard(BuildContext context) async {
    final draft = await showCardEditor(context);
    if (draft == null || !context.mounted) return;
    controller.add(draft.question, draft.answer);
    _toast(context, 'Card added');
  }

  Future<void> _editCard(BuildContext context) async {
    final card = controller.current;
    if (card == null) return;
    final draft = await showCardEditor(context, initial: card);
    if (draft == null || !context.mounted) return;
    controller.update(card.id, draft.question, draft.answer);
    _toast(context, 'Card updated');
  }

  Future<void> _deleteCard(BuildContext context) async {
    final card = controller.current;
    if (card == null) return;
    final confirmed = await confirmDeleteCard(context);
    if (!confirmed || !context.mounted) return;
    controller.delete(card.id);
    _toast(context, 'Card deleted');
  }

  void _shuffle(BuildContext context) {
    controller.shuffle();
    _toast(context, 'Deck shuffled');
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }
}
