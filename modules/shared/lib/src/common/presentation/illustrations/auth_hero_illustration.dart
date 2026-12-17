import 'package:design_system/design_system.dart' hide Assets;
import 'package:flutter/widgets.dart';
import 'package:shared/gen/assets.gen.dart';
import 'package:shared/src/common/presentation/illustrations/auth_hero_colors.dart';

/// The SVG art of `Product/Shared/AuthHero` (`61509:1649`) with its role map
/// ([AuthHeroColors]). Pass it to `DsAuthHeroArt`.
class AuthHeroIllustration implements DsIllustrationArt {
  const AuthHeroIllustration();

  @override
  String get assetPath => Assets.media.authHero;

  @override
  Map<int, Color> colorsOf(BuildContext context) =>
      AuthHeroColors.resolve(context);
}
