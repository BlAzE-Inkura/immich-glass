import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/asset/base_asset.model.dart';
import 'package:immich_mobile/presentation/widgets/images/thumbnail.widget.dart';
import 'package:immich_mobile/providers/asset_viewer/asset_viewer.provider.dart';
import 'package:immich_mobile/providers/infrastructure/timeline.provider.dart';
import 'package:immich_mobile/theme/glass_tokens.dart';
import 'package:immich_mobile/widgets/glass/glass_tile_frame.dart';

const double kFilmstripTile = 52;
const double kFilmstripGap = 6;
const double kFilmstripItemExtent = kFilmstripTile + kFilmstripGap;
const double kFilmstripPadding = 12;

/// Scroll offset that places [index] in the center of the strip.
double filmstripCenterOffset({
  required int index,
  required double viewport,
  required double maxScroll,
  double itemExtent = kFilmstripItemExtent,
  double tileWidth = kFilmstripTile,
  double leadingPadding = kFilmstripPadding,
}) {
  final raw = leadingPadding + index * itemExtent + tileWidth / 2 - viewport / 2;
  if (!raw.isFinite || maxScroll <= 0) {
    return 0;
  }
  return raw.clamp(0.0, maxScroll);
}

/// Neighbor photos from the same [TimelineService] the viewer already holds.
class ViewerFilmstrip extends ConsumerStatefulWidget {
  const ViewerFilmstrip({super.key, required this.currentIndex, required this.onJump});

  final int currentIndex;
  final ValueChanged<int> onJump;

  @override
  ConsumerState<ViewerFilmstrip> createState() => _ViewerFilmstripState();
}

class _ViewerFilmstripState extends ConsumerState<ViewerFilmstrip> {
  final ScrollController _controller = ScrollController();
  int? _centered;
  bool _userDrag = false;
  bool _centerQueued = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _activeIndex(int total) {
    if (total <= 0) {
      return 0;
    }
    final asset = ref.read(assetViewerProvider).currentAsset;
    final fromAsset = asset == null ? null : ref.read(timelineServiceProvider).getIndex(asset.heroTag);
    final index = fromAsset ?? widget.currentIndex;
    return index.clamp(0, total - 1);
  }

  void _scheduleCenter(int index, {required bool animate}) {
    if (_centerQueued) {
      return;
    }
    _centerQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centerQueued = false;
      if (!mounted || !_controller.hasClients || _userDrag) {
        return;
      }
      final position = _controller.position;
      final target = filmstripCenterOffset(
        index: index,
        viewport: position.viewportDimension,
        maxScroll: position.maxScrollExtent,
      );
      if ((position.pixels - target).abs() < 1) {
        _centered = index;
        return;
      }
      if (!animate) {
        _controller.jumpTo(target);
      } else {
        unawaited(
          _controller.animateTo(target, duration: const Duration(milliseconds: 220), curve: Curves.easeOutCubic),
        );
      }
      _centered = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final timeline = ref.watch(timelineServiceProvider);
    // Rebuild when the viewer page changes, even if the parent keeps a stale index.
    ref.watch(assetViewerProvider.select((state) => state.currentAsset?.heroTag));
    final total = timeline.totalAssets;
    if (total <= 1) {
      return const SizedBox.shrink();
    }
    final active = _activeIndex(total);
    if (_centered != active) {
      _scheduleCenter(active, animate: _centered != null);
    }
    if (timeline.getAssetSafe(active) == null) {
      unawaited(
        timeline.loadAssets(active, 1).then((_) {
          if (mounted) {
            setState(() {});
          }
        }),
      );
    }

    return SizedBox(
      height: 64,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification && notification.dragDetails != null) {
            _userDrag = true;
          } else if (notification is ScrollEndNotification) {
            _userDrag = false;
          }
          return false;
        },
        child: ListView.builder(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: kFilmstripPadding),
          itemExtent: kFilmstripItemExtent,
          itemCount: total,
          itemBuilder: (context, index) {
            return _FilmstripThumb(
              index: index,
              selected: index == active,
              asset: timeline.getAssetSafe(index),
              onTap: () => widget.onJump(index),
            );
          },
        ),
      ),
    );
  }
}

class _FilmstripThumb extends StatelessWidget {
  const _FilmstripThumb({required this.index, required this.selected, required this.asset, required this.onTap});

  final int index;
  final bool selected;
  final BaseAsset? asset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: kFilmstripGap),
      child: GestureDetector(
        key: ValueKey('filmstrip-$index'),
        // The thumbnail leaf does not hit-test, so a defer-to-child tap falls through to the photo.
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Align(
          alignment: Alignment.center,
          child: SizedBox(
            width: kFilmstripTile,
            height: kFilmstripTile,
            child: GlassTileFrame(
              selected: selected,
              showCheck: false,
              child: asset == null
                  ? const ColoredBox(color: Color(0xFF111111))
                  : Thumbnail.fromAsset(asset: asset, size: const Size(96, 96)),
            ),
          ),
        ),
      ),
    );
  }
}

String? viewerThumbHash(BaseAsset? asset) {
  if (asset is RemoteAsset) {
    return asset.thumbHash;
  }
  return null;
}

TextStyle glassMono(BuildContext context, {double size = 12, Color? color}) {
  return GlassTokens.of(context).mono(context, size: size, color: color);
}
