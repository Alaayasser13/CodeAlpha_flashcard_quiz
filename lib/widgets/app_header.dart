import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The app name, a welcome message, and deck-level actions.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.onShuffle,
    required this.onShowAll,
  });

  /// Pass `null` to disable the button.
  final VoidCallback? onShuffle;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.style_rounded, color: AppColors.ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'FlipLearn',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Shuffle deck',
              onPressed: onShuffle,
              icon: const Icon(Icons.shuffle_rounded),
            ),
            IconButton(
              tooltip: 'All cards',
              onPressed: onShowAll,
              icon: const Icon(Icons.view_list_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Ready to learn?',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          'Tap the card to flip it and check your answer.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}
