import 'package:design_system/design_system.dart' hide Assets;
import 'package:flutter/widgets.dart';
import 'package:shared/gen/assets.gen.dart';
import 'package:shared/src/common/presentation/illustrations/cover_art_colors.dart';

/// The default cover art (`Mountains` of `Product/Shared/ProfileHeader`) with
/// its role map ([CoverArtColors]). Pass it to `DsCoverArt`.
class CoverArtIllustration implements DsIllustrationArt {
  const CoverArtIllustration();

  @override
  String get assetPath => Assets.media.coverMountains;

  @override
  Map<int, Color> colorsOf(BuildContext context) =>
      CoverArtColors.resolve(context);
}
