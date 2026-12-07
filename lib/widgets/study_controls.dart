import 'package:flutter/material.dart';

/// The Show Answer button, with Previous and Next below it.
class StudyControls extends StatelessWidget {
  const StudyControls({
    super.key,
    required this.revealed,
    required this.canNavigate,
    required this.onToggleReveal,
    required this.onPrevious,
    required this.onNext,
  });

  final bool revealed;
  final bool canNavigate;
  final VoidCallback onToggleReveal;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    const compactPadding = EdgeInsets.symmetric(horizontal: 12);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: onToggleReveal,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          icon: Icon(
            revealed ? Icons.undo_rounded : Icons.visibility_outlined,
          ),
          label: Text(revealed ? 'Show Question' : 'Show Answer'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: canNavigate ? onPrevious : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  padding: compactPadding,
                ),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Previous'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: canNavigate ? onNext : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  padding: compactPadding,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Next'),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
