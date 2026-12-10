import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/asset/base_asset.model.dart';
import 'package:immich_mobile/presentation/widgets/images/thumbnail.widget.dart';
import 'package:immich_mobile/providers/infrastructure/timeline.provider.dart';
import 'package:immich_mobile/theme/glass_tokens.dart';
import 'package:immich_mobile/widgets/glass/glass_tile_frame.dart';

/// Neighbor photos from the same [TimelineService] the viewer already holds.
class ViewerFilmstrip extends ConsumerWidget {
  const ViewerFilmstrip({super.key, required this.currentIndex, required this.onJump});

  final int currentIndex;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeline = ref.watch(timelineServiceProvider);
    final total = timeline.totalAssets;
    if (total <= 1) {
      return const SizedBox.shrink();
    }
    final start = (currentIndex - 6).clamp(0, total - 1);
    final end = (currentIndex + 6).clamp(0, total - 1);
    final indexes = [for (var i = start; i <= end; i++) i];

    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: indexes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, position) {
          final index = indexes[position];
          final asset = timeline.getAssetSafe(index);
          final selected = index == currentIndex;
          return GestureDetector(
            onTap: () => onJump(index),
            child: SizedBox(
              width: 52,
              child: GlassTileFrame(
                selected: selected,
                showCheck: false,
                child: asset == null
                    ? const ColoredBox(color: Color(0xFF111111))
                    : Thumbnail.fromAsset(asset: asset, size: const Size(96, 96)),
              ),
            ),
          );
        },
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
