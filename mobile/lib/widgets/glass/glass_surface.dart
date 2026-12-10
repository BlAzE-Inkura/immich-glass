import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:immich_mobile/theme/glass_tokens.dart';

/// Which edge carries the bright hairline.
enum GlassHighlight { none, top, bottom, end }

/// Frosted surface. Blur is for chrome only; lists should leave [blur] false.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius,
    this.blur = true,
    this.highlight = GlassHighlight.none,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double? radius;
  final bool blur;
  final GlassHighlight highlight;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = this.radius ?? tokens.pillRadius;
    final hairline = Colors.white.withValues(alpha: isDark ? 0.10 : 0.55);
    final bright = Colors.white.withValues(alpha: isDark ? 0.28 : 0.9);
    final fillTop = Colors.white.withValues(alpha: isDark ? 0.09 : 0.62);
    final fillBottom = Colors.white.withValues(alpha: isDark ? 0.05 : 0.38);
    final border = Border(
      top: BorderSide(color: highlight == GlassHighlight.top ? bright : hairline, width: 0.8),
      bottom: BorderSide(color: highlight == GlassHighlight.bottom ? bright : hairline, width: 0.6),
      right: BorderSide(color: highlight == GlassHighlight.end ? bright : hairline, width: 0.6),
      left: BorderSide(color: hairline, width: 0.6),
    );

    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [fillTop, fillBottom]),
      border: border,
    );

    final body = DecoratedBox(
      decoration: decoration,
      child: Padding(padding: padding, child: child),
    );

    if (!blur) {
      return ClipRRect(borderRadius: BorderRadius.circular(radius), child: body);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: tokens.blurSigma, sigmaY: tokens.blurSigma),
        child: body,
      ),
    );
  }
}
