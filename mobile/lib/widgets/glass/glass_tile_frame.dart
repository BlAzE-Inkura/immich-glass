import 'package:flutter/material.dart';
import 'package:immich_mobile/theme/glass_tokens.dart';

/// Glass rim around a photo tile. No blur and no saveLayer, so lists stay cheap.
class GlassTileFrame extends StatelessWidget {
  const GlassTileFrame({
    super.key,
    required this.child,
    this.dayColor,
    this.selected = false,
    this.highlight = false,
    this.showCheck = true,
  });

  final Widget child;
  final Color? dayColor;
  final bool selected;
  final bool highlight;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final radius = tokens.tileRadius;
    return CustomPaint(
      foregroundPainter: _GlassTilePainter(
        radius: radius,
        dayColor: dayColor,
        selected: selected,
        highlight: highlight,
        cyan: tokens.cyan,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            child,
            const Positioned.fill(child: IgnorePointer(child: _TileGloss())),
            if (selected && showCheck)
              const Positioned(top: 6, right: 6, child: Icon(Icons.check_circle, color: Color(0xFF5EEAD4), size: 18)),
          ],
        ),
      ),
    );
  }
}

class _TileGloss extends StatelessWidget {
  const _TileGloss();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment(0.1, 0.35),
          colors: [Color(0x2EFFFFFF), Color(0x00FFFFFF)],
        ),
      ),
    );
  }
}

class _GlassTilePainter extends CustomPainter {
  const _GlassTilePainter({
    required this.radius,
    required this.dayColor,
    required this.selected,
    required this.highlight,
    required this.cyan,
  });

  final double radius;
  final Color? dayColor;
  final bool selected;
  final bool highlight;
  final Color cyan;

  @override
  void paint(Canvas canvas, Size size) {
    final width = highlight ? 6.0 : 3.5;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect.deflate(width / 2), Radius.circular(radius));
    final tint = Color.lerp(Colors.white.withValues(alpha: 0.12), dayColor ?? Colors.transparent, 0.35)!;
    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = selected ? cyan : tint;
    if (selected) {
      frame.maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawRRect(rrect, frame);
      frame.maskFilter = null;
    }
    canvas.drawRRect(rrect, frame);

    final light = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x59FFFFFF), Color(0x00FFFFFF), Color(0x4D000000)],
        stops: [0, 0.45, 1],
      ).createShader(rect);
    canvas.drawRRect(rrect, light);

    final hair = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = Colors.white.withValues(alpha: 0.20);
    canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(0.4), Radius.circular(radius)), hair);
  }

  @override
  bool shouldRepaint(covariant _GlassTilePainter oldDelegate) {
    return oldDelegate.selected != selected ||
        oldDelegate.highlight != highlight ||
        oldDelegate.dayColor != dayColor ||
        oldDelegate.cyan != cyan;
  }
}
