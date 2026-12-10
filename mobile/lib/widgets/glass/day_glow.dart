import 'package:flutter/material.dart';
import 'package:immich_mobile/widgets/glass/thumb_hash_color.dart';

/// Soft color wash behind a section. Gradients only, no blur filter.
class DayGlow extends StatelessWidget {
  const DayGlow({super.key, required this.thumbHash, this.child});

  final String? thumbHash;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = glassGlowColors(thumbHash);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.6),
          radius: 1.15,
          colors: [
            colors.primary.withValues(alpha: 0.35),
            colors.secondary.withValues(alpha: 0.16),
            Colors.transparent,
          ],
          stops: const [0, 0.45, 1],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.8, 0.9),
            radius: 1.0,
            colors: [colors.secondary.withValues(alpha: 0.22), Colors.transparent],
          ),
        ),
        child: child,
      ),
    );
  }
}
