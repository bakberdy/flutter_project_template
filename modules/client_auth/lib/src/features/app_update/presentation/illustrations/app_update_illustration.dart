import 'package:client_auth/gen/assets.gen.dart';
import 'package:design_system/design_system.dart' hide Assets;
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The status scene only the app-update overlays show: `Update Required` of
/// `Shared/Illustration/Status` (Figma page `01 — Base · Shared`).
/// Unmodified Figma export; its colours are the Figma variables it is bound
/// to ([IllustrationColors]), repainted in the current theme.
enum AppUpdateIllustration implements DsIllustrationArt {
  updateRequired('Update Required');

  const AppUpdateIllustration(this.figmaType);

  static const _assets = $AssetsClientAuthIllustrationsGen();

  /// The Figma `Type` of the scene.
  final String figmaType;

  @override
  String get assetPath => _assets.updateRequired;

  @override
  Map<int, Color> colorsOf(BuildContext context) =>
      IllustrationColors.resolve(context);
}
