import 'package:flutter/material.dart';
import 'package:immich_mobile/widgets/glass/glass_surface.dart';

/// Edge that carries the bright hairline of the liquid-glass surface.
enum LiquidGlassHighlight { top, bottom, end }

/// Frosted bar. Photos behind it stay visible through [GlassSurface].
class LiquidGlassBar extends StatelessWidget {
  const LiquidGlassBar({super.key, required this.child, this.highlight = LiquidGlassHighlight.top});

  final Widget child;
  final LiquidGlassHighlight highlight;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      radius: 0,
      highlight: switch (highlight) {
        LiquidGlassHighlight.top => GlassHighlight.top,
        LiquidGlassHighlight.bottom => GlassHighlight.bottom,
        LiquidGlassHighlight.end => GlassHighlight.end,
      },
      child: child,
    );
  }
}
