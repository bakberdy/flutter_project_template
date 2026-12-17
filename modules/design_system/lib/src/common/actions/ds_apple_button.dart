import 'package:design_system/gen/assets.gen.dart';
import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/theme/ds_color_scheme.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// The title of a third-party sign-in button. Apple and Google allow only
/// these three wordings, localized by the design system.
enum DsSignInTitle {
  signIn,
  signUp,
  continueWith;

  String apple(DesignSystemLocalizations l10n) => switch (this) {
    signIn => l10n.appleButtonSignIn,
    signUp => l10n.appleButtonSignUp,
    continueWith => l10n.appleButtonContinue,
  };

  String google(DesignSystemLocalizations l10n) => switch (this) {
    signIn => l10n.googleButtonSignIn,
    signUp => l10n.googleButtonSignUp,
    continueWith => l10n.googleButtonContinue,
  };
}

/// Figma property `Style` of `Shared/Button/Apple`.
enum DsAppleButtonStyle {
  /// On white and light backgrounds; the default.
  whiteOutline(SignInWithAppleButtonStyle.whiteOutlined),

  /// On light backgrounds when Apple is the main sign-in option.
  black(SignInWithAppleButtonStyle.black),

  /// Only on dark backgrounds.
  white(SignInWithAppleButtonStyle.white);

  const DsAppleButtonStyle(this.system);

  /// The matching style of the system button drawn on iOS.
  final SignInWithAppleButtonStyle system;
}

/// `Shared/Button/Apple`: "Sign in with Apple" per the Apple HIG.
///
/// On iOS it is the system-styled `SignInWithAppleButton` of
/// `sign_in_with_apple`, given the localized [title], the standard height and
/// the mapped [style]. Elsewhere it is drawn from the Figma component: the
/// official logo as tall as the button and the title at 43 % of the height.
/// It fills the width of its parent, at least 140 wide. Sign-in itself is
/// the caller's job.
class DsAppleButton extends StatelessWidget {
  const DsAppleButton({
    required this.onPressed,
    this.title = DsSignInTitle.continueWith,
    this.style = DsAppleButtonStyle.whiteOutline,
    super.key,
  });

  final VoidCallback? onPressed;

  /// Figma `Title`.
  final DsSignInTitle title;

  /// Figma `Style`.
  final DsAppleButtonStyle style;

  /// Apple HIG: the title is 43 % of the button height.
  static const double _titleScale = 0.43;

  @override
  Widget build(BuildContext context) {
    final text = title.apple(DesignSystemLocalizations.of(context));

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return SignInWithAppleButton(
        onPressed: onPressed,
        text: text,
        height: DsSize.buttonMedium,
        style: style.system,
        borderRadius: DsShape.radiusFull,
      );
    }

    // Apple and Google fix these colors: the light design-system roles in both
    // themes, as drawn in Figma.
    final scheme = DsColorScheme.light();
    final (Color background, Color content) = switch (style) {
      DsAppleButtonStyle.black => (scheme.shadow, scheme.onPrimary),
      DsAppleButtonStyle.whiteOutline || DsAppleButtonStyle.white => (
        scheme.surfaceContainerLowest,
        scheme.shadow,
      ),
    };

    return DsActionFrame(
      style: DsActionStyle(
        background: background,
        border: style == DsAppleButtonStyle.whiteOutline
            ? BorderSide(
                color: content,
                // The token decides the width, not Flutter's default.
                // ignore: avoid_redundant_argument_values
                width: DsSize.strokeDefault,
              )
            : null,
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
          children: [
            Assets.brand.appleLogo.svg(
              height: DsSize.buttonMedium,
              colorFilter: ColorFilter.mode(content, BlendMode.srcIn),
            ),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.dsText.labelLarge?.copyWith(
                  fontSize: DsSize.buttonMedium * _titleScale,
                  color: content,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
