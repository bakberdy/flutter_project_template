import 'package:design_system/src/foundation/assets/ds_assets.dart';
import 'package:design_system/src/foundation/theme/extensions/ds_brand_colors.dart';
import 'package:design_system/src/foundation/theme/extensions/ds_elevations.dart';
import 'package:design_system/src/foundation/theme/extensions/ds_emphasized_text_theme.dart';
import 'package:design_system/src/foundation/tokens/ds_window_size.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 5. The only way widgets read theme-dependent values.
extension BuildContextDsX on BuildContext {
  ColorScheme get dsColors => Theme.of(this).colorScheme;

  DsBrandColors get dsBrand => _dsExtension('DsBrandColors');

  TextTheme get dsText => Theme.of(this).textTheme;

  /// Whether the theme is light or dark.
  Brightness get dsBrightness => Theme.of(this).brightness;

  /// The platform whose look the theme asks for: the host platform, unless
  /// the catalogue (a device frame) or a test overrides it.
  TargetPlatform get dsPlatform => Theme.of(this).platform;

  DsEmphasizedTextTheme get dsTextEmphasized =>
      _dsExtension('DsEmphasizedTextTheme');

  DsElevations get dsElevations => _dsExtension('DsElevations');

  DsAssets get dsAssets => const DsAssets();

  /// Whether the platform asks for reduced motion
  /// (`MediaQuery.disableAnimations`): components then use
  /// `DsMotion.durationReduced` or skip the motion.
  bool get dsReduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  /// The size class of the window ([MediaQuery.sizeOf]): screens and shells
  /// pick their layout from it.
  DsWindowSize get dsWindowSize => DsWindowSize.of(MediaQuery.sizeOf(this));

  T _dsExtension<T extends ThemeExtension<T>>(String name) =>
      Theme.of(this).extension<T>() ??
      (throw StateError(
        '$name is not registered in ThemeData.extensions; '
        'build the app theme with DsTheme.light() or DsTheme.dark().',
      ));
}
