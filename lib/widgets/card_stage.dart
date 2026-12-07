import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import 'flip_card.dart';

/// Shows the current card and animates between cards when it changes.
class CardStage extends StatelessWidget {
  const CardStage({
    super.key,
    required this.card,
    required this.revealed,
    required this.onTap,
  });

  final Flashcard card;
  final bool revealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 280),
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      // A new key per card makes the old card fade out while the new one
      // fades in, so the next answer is never visible during the change.
      child: FlipCard(
        key: ValueKey(card.id),
        question: card.question,
        answer: card.answer,
        revealed: revealed,
        onTap: onTap,
      ),
    );
  }
}
