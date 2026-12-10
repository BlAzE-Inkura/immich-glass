import 'package:flutter/material.dart';

/// Design tokens for Immich Glass. Dark is the OLED preset; light keeps the PR #1 glass usable.
@immutable
class GlassTokens extends ThemeExtension<GlassTokens> {
  const GlassTokens({
    required this.background,
    required this.teal,
    required this.cyan,
    required this.muted,
    required this.onGlass,
    required this.sheetRadius,
    required this.pillRadius,
    required this.tileRadius,
    required this.blurSigma,
    required this.fontFamily,
    required this.monoFamily,
  });

  static const fontFamilyName = 'Inter';
  static const monoFamilyName = 'JetBrainsMono';

  final Color background;
  final Color teal;
  final Color cyan;
  final Color muted;
  final Color onGlass;
  final double sheetRadius;
  final double pillRadius;
  final double tileRadius;
  final double blurSigma;
  final String fontFamily;
  final String monoFamily;

  static const dark = GlassTokens(
    background: Color(0xFF000000),
    teal: Color(0xFF0F766E),
    cyan: Color(0xFF5EEAD4),
    muted: Color(0xFF7B868C),
    onGlass: Colors.white,
    sheetRadius: 28,
    pillRadius: 22,
    tileRadius: 14,
    blurSigma: 20,
    fontFamily: fontFamilyName,
    monoFamily: monoFamilyName,
  );

  static const light = GlassTokens(
    background: Color(0xFFF7F7F8),
    teal: Color(0xFF0F766E),
    cyan: Color(0xFF0F766E),
    muted: Color(0xFF5C676C),
    onGlass: Color(0xFF1B1B1B),
    sheetRadius: 28,
    pillRadius: 22,
    tileRadius: 14,
    blurSigma: 20,
    fontFamily: fontFamilyName,
    monoFamily: monoFamilyName,
  );

  static GlassTokens of(BuildContext context) {
    return Theme.of(context).extension<GlassTokens>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  TextStyle mono(BuildContext context, {double size = 12, Color? color, FontWeight weight = FontWeight.w500}) {
    return TextStyle(fontFamily: monoFamily, fontSize: size, fontWeight: weight, color: color ?? muted, height: 1.2);
  }

  @override
  GlassTokens copyWith({
    Color? background,
    Color? teal,
    Color? cyan,
    Color? muted,
    Color? onGlass,
    double? sheetRadius,
    double? pillRadius,
    double? tileRadius,
    double? blurSigma,
    String? fontFamily,
    String? monoFamily,
  }) {
    return GlassTokens(
      background: background ?? this.background,
      teal: teal ?? this.teal,
      cyan: cyan ?? this.cyan,
      muted: muted ?? this.muted,
      onGlass: onGlass ?? this.onGlass,
      sheetRadius: sheetRadius ?? this.sheetRadius,
      pillRadius: pillRadius ?? this.pillRadius,
      tileRadius: tileRadius ?? this.tileRadius,
      blurSigma: blurSigma ?? this.blurSigma,
      fontFamily: fontFamily ?? this.fontFamily,
      monoFamily: monoFamily ?? this.monoFamily,
    );
  }

  @override
  GlassTokens lerp(GlassTokens? other, double t) {
    if (other == null) {
      return this;
    }
    return GlassTokens(
      background: Color.lerp(background, other.background, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      cyan: Color.lerp(cyan, other.cyan, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      onGlass: Color.lerp(onGlass, other.onGlass, t)!,
      sheetRadius: sheetRadius + (other.sheetRadius - sheetRadius) * t,
      pillRadius: pillRadius + (other.pillRadius - pillRadius) * t,
      tileRadius: tileRadius + (other.tileRadius - tileRadius) * t,
      blurSigma: blurSigma + (other.blurSigma - blurSigma) * t,
      fontFamily: t < 0.5 ? fontFamily : other.fontFamily,
      monoFamily: t < 0.5 ? monoFamily : other.monoFamily,
    );
  }
}

/// OLED dark surfaces and cyan primary. Callers keep the light scheme as-is.
ColorScheme glassOledDarkScheme(ColorScheme base) {
  const cyan = Color(0xFF5EEAD4);
  return base.copyWith(
    brightness: Brightness.dark,
    surface: const Color(0xFF000000),
    primary: cyan,
    onPrimary: const Color(0xFF042F2C),
    primaryContainer: const Color(0xFF0F766E),
    onPrimaryContainer: cyan,
    surfaceContainerLowest: const Color(0xFF000000),
    surfaceContainerLow: const Color(0xFF0A0A0A),
    surfaceContainer: const Color(0xFF101010),
    surfaceContainerHigh: const Color(0xFF161616),
    surfaceContainerHighest: const Color(0xFF1C1C1C),
    surfaceDim: const Color(0xFF000000),
    surfaceBright: const Color(0xFF1A1A1A),
    onSurface: Colors.white,
    onSurfaceVariant: const Color(0xFF7B868C),
  );
}
