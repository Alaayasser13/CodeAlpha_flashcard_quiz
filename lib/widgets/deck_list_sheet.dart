import 'package:flutter/material.dart';

import '../state/deck_controller.dart';
import '../theme/app_theme.dart';

/// Opens a bottom sheet listing every card so the user can jump to one.
Future<void> showDeckList(BuildContext context, DeckController controller) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => DeckListSheet(controller: controller),
  );
}

class DeckListSheet extends StatelessWidget {
  const DeckListSheet({super.key, required this.controller});

  final DeckController controller;

  @override
  Widget build(BuildContext context) {
    final cards = controller.cards;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'All cards (${cards.length})',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: cards.length,
              itemBuilder: (context, i) {
                return ListTile(
                  selected: i == controller.index,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.lavender,
                    foregroundColor: AppColors.ink,
                    child: Text('${i + 1}'),
                  ),
                  title: Text(
                    cards[i].question,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    controller.jumpTo(i);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
