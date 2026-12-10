import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/bottom_bar.widget.dart';
import 'package:immich_mobile/providers/asset_viewer/asset_viewer.provider.dart';

class ViewerBottomAppBar extends ConsumerWidget {
  const ViewerBottomAppBar({super.key, this.filmstrip});

  final Widget? filmstrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showingControls = ref.watch(assetViewerProvider.select((s) => s.showingControls));
    final double opacity =
        ref.watch(assetViewerProvider.select((s) => s.backgroundOpacity)) * (showingControls ? 1 : 0);

    // Keep the filmstrip tappable while controls are visible. Opacity can dip below 1
    // during a dismiss drag; ignoring those hits let taps fall through to the photo.
    return IgnorePointer(
      ignoring: !showingControls,
      child: AnimatedOpacity(
        opacity: opacity,
        duration: Durations.short2,
        child: ViewerBottomBar(filmstrip: filmstrip),
      ),
    );
  }
}
