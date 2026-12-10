import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immich_mobile/widgets/glass/thumb_hash_color.dart';

void main() {
  test('average color comes from the header without decoding AC terms', () {
    final bytes = thumbHashHeader(l: 1, p: 0, q: 0);
    final average = ThumbHashAverage.fromBytes(bytes);
    expect(average, isNotNull);
    expect(average!.r, greaterThan(0.9));
    expect(average.g, greaterThan(0.9));
    expect(average.b, greaterThan(0.9));
  });

  test('missing hash falls back to teal and a short hash is ignored', () {
    final missing = glassGlowColors(null);
    expect(missing.primary, const Color(0xFF0F766E));
    expect(ThumbHashAverage.fromBase64(''), isNull);
    expect(ThumbHashAverage.fromBase64(base64Encode([1, 2])), isNull);
  });

  test('glow lightness stays at or below 55 percent', () {
    final bytes = thumbHashHeader(l: 1, p: 0, q: 0);
    final glow = glassGlowColors(base64Encode(bytes));
    final lightness = HSLColor.fromColor(glow.primary).lightness;
    expect(lightness, lessThanOrEqualTo(0.55));
  });
}
