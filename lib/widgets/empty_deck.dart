import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shown when the deck has no cards.
class EmptyDeck extends StatelessWidget {
  const EmptyDeck({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: AppColors.lavenderSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.style_outlined,
              size: 44,
              color: AppColors.violet,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your deck is empty',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a card with a question on the front and an answer on the back.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create your first card'),
          ),
        ],
      ),
    );
  }
}
