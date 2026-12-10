import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Average color from a ThumbHash header. Does not decode the image.
class ThumbHashAverage {
  const ThumbHashAverage({required this.r, required this.g, required this.b, required this.a});

  final double r;
  final double g;
  final double b;
  final double a;

  static ThumbHashAverage? fromBase64(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    try {
      return fromBytes(base64Decode(base64.normalize(value)));
    } on FormatException {
      return null;
    }
  }

  static ThumbHashAverage? fromBytes(List<int> hash) {
    if (hash.length < 5) {
      return null;
    }
    final header = hash[0] | (hash[1] << 8) | (hash[2] << 16);
    final l = (header & 63) / 63.0;
    final p = ((header >> 6) & 63) / 31.5 - 1;
    final q = ((header >> 12) & 63) / 31.5 - 1;
    final hasAlpha = (header >> 23) != 0;
    final alpha = hasAlpha && hash.length > 5 ? (hash[5] & 15) / 15.0 : 1.0;
    final blue = l - (2 / 3) * p;
    final red = (3 * l - blue + q) / 2;
    final green = red - q;
    return ThumbHashAverage(
      r: red.clamp(0.0, 1.0),
      g: green.clamp(0.0, 1.0),
      b: blue.clamp(0.0, 1.0),
      a: alpha.clamp(0.0, 1.0),
    );
  }

  Color toColor() {
    return Color.fromARGB(255, (r * 255).round(), (g * 255).round(), (b * 255).round());
  }
}

/// Glow pair for a photo. Saturation is lifted and lightness is capped near 55%.
({Color primary, Color secondary}) glassGlowColors(String? thumbHash) {
  final average = ThumbHashAverage.fromBase64(thumbHash);
  if (average == null) {
    const teal = Color(0xFF0F766E);
    return (primary: teal, secondary: teal);
  }
  final tuned = _tune(average.toColor());
  final hsl = HSLColor.fromColor(tuned);
  final shifted = hsl.withHue((hsl.hue + 30) % 360).toColor();
  return (primary: tuned, secondary: shifted);
}

Color _tune(Color color) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withSaturation((hsl.saturation * 1.35).clamp(0.0, 1.0))
      .withLightness(hsl.lightness.clamp(0.0, 0.54))
      .toColor();
}

/// Builds a header whose DC terms decode to the given LPQ values, for tests.
Uint8List thumbHashHeader({required double l, required double p, required double q}) {
  final lBits = (63 * l).round().clamp(0, 63);
  final pBits = (31.5 + 31.5 * p).round().clamp(0, 63);
  final qBits = (31.5 + 31.5 * q).round().clamp(0, 63);
  final header = lBits | (pBits << 6) | (qBits << 12);
  return Uint8List.fromList([header & 255, (header >> 8) & 255, (header >> 16) & 255, 0, 0]);
}
