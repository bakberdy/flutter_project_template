import 'package:flutter/widgets.dart';

/// A scene drawn from an SVG file and repainted in the colours of the
/// current theme.
///
/// The design system holds no scene of its own: a module that owns an
/// SVG file describes it with this contract and passes it to
/// `DsIllustration`, `DsStateView`, `DsAnswerPage`,
/// `DsAuthHeroArt` or `DsCoverArt`. The role map of the file (which
/// exported colour is which theme role) lives with the file, in the module
/// that owns it.
abstract interface class DsIllustrationArt {
  /// Bundle key of the SVG file, with the package prefix of the module that
  /// owns it (`packages/<module>/assets/...`), as the generated asset
  /// classes give it.
  String get assetPath;

  /// Opaque exported ARGB colour of the file -> the colour it is painted
  /// in under [context]. A colour that is not a key stays as exported; the
  /// alpha of the file is kept.
  Map<int, Color> colorsOf(BuildContext context);
}
