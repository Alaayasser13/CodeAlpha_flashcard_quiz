import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// "Card 1 of 10", a progress bar, and the edit and delete buttons for the
/// card being shown.
class CardStatusBar extends StatelessWidget {
  const CardStatusBar({
    super.key,
    required this.position,
    required this.total,
    required this.onEdit,
    required this.onDelete,
  });

  /// Zero-based index of the current card.
  final int position;
  final int total;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Card ${position + 1} of $total',
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.inkMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Edit card',
              onPressed: onEdit,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.lavenderSoft,
                foregroundColor: AppColors.ink,
              ),
              icon: const Icon(Icons.edit_outlined),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Delete card',
              onPressed: onDelete,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.rose,
                foregroundColor: AppColors.danger,
              ),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: 4),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: (position + 1) / total),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 8,
            color: const Color(0xFF9A8CF5),
            backgroundColor: const Color(0xFFE7E2FB),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ],
    );
  }
}
