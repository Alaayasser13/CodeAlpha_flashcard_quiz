import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A card that flips around its vertical axis between a question side and an
/// answer side. The flip is driven by [revealed]; tapping calls [onTap].
class FlipCard extends StatefulWidget {
  const FlipCard({
    super.key,
    required this.question,
    required this.answer,
    required this.revealed,
    required this.onTap,
  });

  final String question;
  final String answer;
  final bool revealed;
  final VoidCallback onTap;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  static const _flipDuration = Duration(milliseconds: 550);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _flipDuration,
    value: widget.revealed ? 1 : 0,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  @override
  void didUpdateWidget(FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revealed == widget.revealed) return;
    // Respect the system "reduce motion" setting.
    final skipAnimation = MediaQuery.disableAnimationsOf(context);
    _controller.duration = skipAnimation ? Duration.zero : _flipDuration;
    if (widget.revealed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      hint: widget.revealed
          ? 'Tap to show the question'
          : 'Tap to show the answer',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedBuilder(
            animation: _progress,
            builder: (context, _) {
              final angle = _progress.value * math.pi;
              // Past the halfway point the card is edge-on, so swap faces.
              final showingBack = angle > math.pi / 2;

              final Widget face = showingBack
                  // Turn the back face around so its text is not mirrored.
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: _CardFace(
                        label: 'Answer',
                        icon: Icons.lightbulb_outline_rounded,
                        text: widget.answer,
                        hint: 'Tap to see the question again',
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.mintSoft, AppColors.sky],
                        ),
                        chipColor: AppColors.mint,
                        borderColor: const Color(0xFFBFE3D5),
                      ),
                    )
                  : _CardFace(
                      label: 'Question',
                      icon: Icons.help_outline_rounded,
                      text: widget.question,
                      hint: 'Tap the card to flip it',
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.white, AppColors.lavenderSoft],
                      ),
                      chipColor: AppColors.lavender,
                      borderColor: AppColors.line,
                    );

              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0011) // perspective
                  ..rotateY(angle),
                child: face,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.label,
    required this.icon,
    required this.text,
    required this.hint,
    required this.gradient,
    required this.chipColor,
    required this.borderColor,
  });

  final String label;
  final IconData icon;
  final String text;
  final String hint;
  final Gradient gradient;
  final Color chipColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox.expand(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: borderColor),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 28,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: _LabelChip(label: label, icon: icon, color: chipColor),
              ),
              Expanded(
                child: Center(
                  // Long text scrolls instead of overflowing the card.
                  child: SingleChildScrollView(
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.touch_app_outlined,
                    size: 16,
                    color: AppColors.inkMuted,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      hint,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.ink),
            const SizedBox(width: 6),
            Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
