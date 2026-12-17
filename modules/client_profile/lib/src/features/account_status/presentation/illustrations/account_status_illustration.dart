import 'package:client_profile/gen/assets.gen.dart';
import 'package:design_system/design_system.dart' hide Assets;
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The status scenes only the account-status screens show: `Blocked` and
/// `Deleting` of `Shared/Illustration/Status` (Figma page `01 — Base ·
/// Shared`). Unmodified Figma exports; their colours are the Figma variables
/// they are bound to ([IllustrationColors]), repainted in the current theme.
enum AccountStatusIllustration implements DsIllustrationArt {
  blocked('Blocked'),
  deleting('Deleting');

  const AccountStatusIllustration(this.figmaType);

  static const _assets = $AssetsClientProfileIllustrationsGen();

  /// The Figma `Type` of the scene.
  final String figmaType;

  @override
  String get assetPath => switch (this) {
    AccountStatusIllustration.blocked => _assets.blocked,
    AccountStatusIllustration.deleting => _assets.deleting,
  };

  @override
  Map<int, Color> colorsOf(BuildContext context) =>
      IllustrationColors.resolve(context);
}
