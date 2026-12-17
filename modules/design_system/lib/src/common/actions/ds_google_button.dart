import 'package:design_system/gen/assets.gen.dart';
import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/ds_apple_button.dart';
import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/theme/ds_color_scheme.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Theme` of `Shared/Button/Google`.
enum DsGoogleButtonTheme {
  /// `Surface Container`, no stroke.
  neutral,

  /// `Surface Container Lowest` with an `Outline` stroke; the default on
  /// light screens, next to the Apple White Outline button.
  light,

  /// `Inverse Surface` with an `Outline` stroke.
  dark,
}

/// `Shared/Button/Google`: "Sign in with Google" per the Google Identity
/// branding guidelines, drawn from the Figma component on every platform.
///
/// The official full-colour "G", a 12 dp gap and the localized [title] in
/// `label/large`, centred. It fills the width of its parent, at least 140
/// wide and 48 high. Sign-in itself is the caller's job.
class DsGoogleButton extends StatelessWidget {
  const DsGoogleButton({
    required this.onPressed,
    this.title = DsSignInTitle.continueWith,
    this.theme = DsGoogleButtonTheme.light,
    super.key,
  });

  final VoidCallback? onPressed;

  /// Figma `Title`.
  final DsSignInTitle title;

  /// Figma `Theme`.
  final DsGoogleButtonTheme theme;

  @override
  Widget build(BuildContext context) {
    // Apple and Google fix these colors: the light design-system roles in both
    // themes, as drawn in Figma.
    final scheme = DsColorScheme.light();
    final outline = BorderSide(
      color: scheme.outline,
      // The token decides the width, not Flutter's default.
      // ignore: avoid_redundant_argument_values
      width: DsSize.strokeDefault,
    );
    final (
      Color background,
      Color content,
      BorderSide? border,
    ) = switch (theme) {
      DsGoogleButtonTheme.neutral => (
        scheme.surfaceContainer,
        scheme.onSurface,
        null,
      ),
      DsGoogleButtonTheme.light => (
        scheme.surfaceContainerLowest,
        scheme.onSurface,
        outline,
      ),
      DsGoogleButtonTheme.dark => (
        scheme.inverseSurface,
        scheme.onInverseSurface,
        outline,
      ),
    };

    return DsActionFrame(
      style: DsActionStyle(
        background: background,
        border: border,
        content: content,
        stateLayer: content,
        focusRing: context.dsElevations.focusIndicator.color,
      ),
      shape: DsShape.shapeFull,
      enabled: onPressed != null,
      onTap: onPressed,
      minSize: const Size(
        DsSize.brandButtonMinWidth,
        DsSize.buttonMedium,
      ),
      padding: const EdgeInsets.symmetric(horizontal: DsSpacing.spacing16),
      child: Align(
        heightFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: DsSpacing.spacing12,
          children: [
            Assets.brand.googleLogo.svg(
              width: DsSize.googleLogo,
              height: DsSize.googleLogo,
            ),
            Flexible(
              child: Text(
                title.google(DesignSystemLocalizations.of(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.dsText.labelLarge?.copyWith(color: content),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
