import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/asset/base_asset.model.dart';
import 'package:immich_mobile/domain/models/exif.model.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/appears_in_details.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/asset_owner_details.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/date_time_details.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/description.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/drag_handle.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/location_details.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/people_details.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/rating_details.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/tag_details.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/technical_details.widget.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/filmstrip.widget.dart';
import 'package:immich_mobile/providers/infrastructure/asset_viewer/asset.provider.dart';
import 'package:immich_mobile/theme/glass_tokens.dart';
import 'package:immich_mobile/widgets/glass/day_glow.dart';
import 'package:immich_mobile/widgets/glass/glass_surface.dart';
import 'package:immich_mobile/widgets/glass/thumb_hash_color.dart';

class AssetDetails extends ConsumerWidget {
  final BaseAsset asset;
  final double minHeight;

  const AssetDetails({super.key, required this.asset, required this.minHeight});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exifInfo = ref.watch(assetExifProvider(asset)).valueOrNull;

    final tokens = GlassTokens.of(context);
    final glow = glassGlowColors(viewerThumbHash(asset));
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      child: DayGlow(
        thumbHash: viewerThumbHash(asset),
        child: GlassSurface(
          radius: tokens.sheetRadius,
          highlight: GlassHighlight.top,
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragHandle(),
                if (exifInfo != null) _ExifMonoLine(exifInfo: exifInfo, accent: glow.primary),
                DateTimeDetails(asset: asset, exifInfo: exifInfo),
                AssetOwnerDetails(asset: asset),
                SheetAssetDescription(asset: asset, exifInfo: exifInfo),
                PeopleDetails(asset: asset),
                LocationDetails(asset: asset, exifInfo: exifInfo),
                TechnicalDetails(asset: asset, exifInfo: exifInfo),
                RatingDetails(exifInfo: exifInfo),
                AppearsInDetails(asset: asset),
                TagDetails(asset: asset),
                SizedBox(height: context.padding.bottom + 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExifMonoLine extends StatelessWidget {
  const _ExifMonoLine({required this.exifInfo, required this.accent});

  final ExifInfo exifInfo;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final parts = <String>[
      if (exifInfo.model != null && exifInfo.model!.isNotEmpty) exifInfo.model!,
      if (exifInfo.fNumber.isNotEmpty) 'f/${exifInfo.fNumber}',
      if (exifInfo.exposureTime.isNotEmpty) exifInfo.exposureTime.replaceAll(' s', ''),
      if (exifInfo.iso != null) 'ISO ${exifInfo.iso}',
    ];
    if (parts.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(parts.join(' · '), style: GlassTokens.of(context).mono(context, size: 12, color: accent)),
    );
  }
}
