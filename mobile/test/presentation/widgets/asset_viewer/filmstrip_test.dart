import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/asset/base_asset.model.dart';
import 'package:immich_mobile/domain/models/timeline.model.dart';
import 'package:immich_mobile/domain/services/timeline.service.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/filmstrip.widget.dart';
import 'package:immich_mobile/providers/infrastructure/timeline.provider.dart';
import 'package:immich_mobile/theme/glass_tokens.dart';

import '../../../unit/factories/local_asset_factory.dart';

TimelineService _timeline(List<BaseAsset> assets) {
  return TimelineService((
    assetSource: (index, count) async {
      final end = math.min(index + count, assets.length);
      if (index >= assets.length) {
        return const [];
      }
      return assets.sublist(index, end);
    },
    bucketSource: () => Stream.value([Bucket(assetCount: assets.length)]),
    origin: TimelineOrigin.main,
  ));
}

Future<void> _pumpStrip(
  WidgetTester tester, {
  required TimelineService timeline,
  required int currentIndex,
  required ValueChanged<int> onJump,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [timelineServiceProvider.overrideWithValue(timeline)],
      child: MaterialApp(
        theme: ThemeData(brightness: Brightness.dark, extensions: const [GlassTokens.dark]),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              height: 64,
              child: ViewerFilmstrip(currentIndex: currentIndex, onJump: onJump),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('center offset uses the asset index and stays inside the scroll range', () {
    expect(filmstripCenterOffset(index: 0, viewport: 400, maxScroll: 1000), 0);
    final mid = filmstripCenterOffset(index: 10, viewport: 400, maxScroll: 2000);
    expect(mid, greaterThan(0));
    expect(filmstripCenterOffset(index: 80, viewport: 400, maxScroll: 100), 100);
  });

  testWidgets('tapping a thumbnail jumps to that asset index', (tester) async {
    final assets = List.generate(12, (index) => LocalAssetFactory.create(id: 'asset-$index', name: 'photo-$index.jpg'));
    final timeline = _timeline(assets);
    addTearDown(timeline.dispose);
    final jumps = <int>[];

    await _pumpStrip(tester, timeline: timeline, currentIndex: 1, onJump: jumps.add);
    expect(find.byKey(const ValueKey('filmstrip-4')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('filmstrip-4')));
    await tester.pump();

    expect(jumps, [4]);
  });

  testWidgets('changing the current asset scrolls that thumbnail toward the center', (tester) async {
    final assets = List.generate(24, (index) => LocalAssetFactory.create(id: 'asset-$index', name: 'photo-$index.jpg'));
    final timeline = _timeline(assets);
    addTearDown(timeline.dispose);
    final index = ValueNotifier(0);
    addTearDown(index.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [timelineServiceProvider.overrideWithValue(timeline)],
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark, extensions: const [GlassTokens.dark]),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                height: 64,
                child: ValueListenableBuilder<int>(
                  valueListenable: index,
                  builder: (_, value, _) => ViewerFilmstrip(currentIndex: value, onJump: (_) {}),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final before = tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

    index.value = 18;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.widget<ViewerFilmstrip>(find.byType(ViewerFilmstrip)).currentIndex, 18);
    final scrollables = tester.stateList<ScrollableState>(find.byType(Scrollable));
    final position = scrollables.single.position;
    expect(
      position.pixels,
      greaterThan(before),
      reason:
          'pixels=${position.pixels} max=${position.maxScrollExtent} viewport=${position.viewportDimension} before=$before',
    );
    expect(find.byKey(const ValueKey('filmstrip-18')), findsOneWidget);
  });
}
