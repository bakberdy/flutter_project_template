import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/feedback/internal/ds_banner_title_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Tone` of `Shared/Banner`: the icon and its colour. The
/// title, not the colour, carries the meaning.
enum DsBannerTone {
  /// Icon `Info` in `Brand`; announced as a status.
  info(DsIcons.info, alert: false),

  /// Icon `Warning` in `Tertiary`; announced as a status.
  warning(DsIcons.warning, alert: false),

  /// Icon `Error` in `Error`; announced as an alert.
  error(DsIcons.error, alert: true),

  /// Icon `Status/Success` in `Primary`; announced as a status.
  success(DsIcons.statusSuccess, alert: false),

  /// Icon `Offline` in `On Surface Variant`; announced as an alert.
  offline(DsIcons.offline, alert: true);

  const DsBannerTone(this.icon, {required this.alert});

  /// The Figma default `Icon` of the tone.
  final DsIcons icon;

  /// Whether screen readers treat the banner as an alert, not a status.
  final bool alert;
}

/// Figma property `Layout` of `Shared/Banner`.
enum DsBannerLayout {
  /// Inside the content, Corner/Large.
  inline,

  /// Across the screen under the app bar or header, square corners.
  fullWidth,
}

/// `Shared/Banner`: a persistent message about the account or the system
/// ("No connection", "Confirm your phone") that does not block the screen
/// and never goes away by itself. Results of an action are snackbars,
/// decisions are dialogs.
///
/// The container of the tone (Info `Secondary Container`, Warning
/// `Tertiary Container`, Error `Error Container`, Success `Surface
/// Container Highest`, Offline `Surface Container High`) behind a 20 dp
/// tone icon, the [title] and the optional [message] (`body/medium`, the
/// matching `On …` colour) and up to two text actions (`Shared/Button/Text` Small); texts
/// wrap and are never cut. Without a message (`Content=Title`) it is one
/// row of at least 48 with the actions at the end; when the title does not
/// fit on one line beside the actions, it takes the full width and the
/// actions move under it, at the end. With a
/// message (`Content=Title + Message`) the actions sit under the text, at
/// the end.
///
/// [onClose] null is `Show Close=false`; the close button calls it and the
/// caller removes the banner. Fills the width its parent gives (360
/// where it is unbounded). Announced as a status or an alert and as a
/// live region.
class DsBanner extends StatelessWidget {
  const DsBanner({
    required this.title,
    this.tone = DsBannerTone.info,
    this.layout = DsBannerLayout.inline,
    this.message,
    this.showIcon = true,
    this.icon,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.primaryActionLoading = false,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.onClose,
    super.key,
  }) : assert(title != '', 'A banner needs a title');

  /// Figma `Title`.
  final String title;
  final DsBannerTone tone;
  final DsBannerLayout layout;

  /// Figma `Message`; null is `Content=Title`.
  final String? message;

  /// Figma `Show Icon`.
  final bool showIcon;

  /// Figma `Icon` swap; null uses the icon of the [tone].
  final DsIcons? icon;

  /// Figma `Primary Action`; null is `Show Actions=false`.
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;

  /// The primary action runs: its button shows the loading state (the
  /// label hides, a spinner takes its place, taps are ignored).
  final bool primaryActionLoading;

  /// Figma `Secondary Action`; null is `Show Secondary Action=false`.
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  /// Figma `Show Close` and the close callback.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final message = this.message;
    final onClose = this.onClose;
    final primaryLabel = primaryActionLabel;
    final secondaryLabel = secondaryActionLabel;
    final iconColor = switch (tone) {
      DsBannerTone.info => context.dsBrand.brand,
      DsBannerTone.warning => scheme.tertiary,
      DsBannerTone.error => scheme.error,
      DsBannerTone.success => scheme.primary,
      DsBannerTone.offline => scheme.onSurfaceVariant,
    };
    // Figma `Background Tint` and the text on it, one container per tone.
    final (background, onBackground) = switch (tone) {
      DsBannerTone.info => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      DsBannerTone.warning => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      DsBannerTone.error => (scheme.errorContainer, scheme.onErrorContainer),
      DsBannerTone.success => (
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      DsBannerTone.offline => (scheme.surfaceContainerHigh, scheme.onSurface),
    };

    final iconBadge = showIcon
        ? SizedBox.square(
            dimension: DsSize.bannerIconBadge,
            child: Center(
              child: DsIcon(
                icon ?? tone.icon,
                size: DsSize.bannerIcon,
                color: iconColor,
              ),
            ),
          )
        : null;
    final titleText = Text(
      title,
      style: text.bodyMedium?.copyWith(color: onBackground),
    );
    final close = onClose == null
        ? null
        : DsIconButton(
            icon: DsIcons.close,
            semanticLabel: context.designL10n.feedbackClose,
            onPressed: onClose,
            type: DsButtonType.text,
          );
    final actions = [
      if (primaryLabel != null)
        DsButton(
          label: primaryLabel,
          onPressed: onPrimaryAction,
          loading: primaryActionLoading,
          type: DsButtonType.text,
          size: DsButtonSize.small,
          expand: false,
        ),
      if (secondaryLabel != null)
        DsButton(
          label: secondaryLabel,
          onPressed: onSecondaryAction,
          type: DsButtonType.text,
          size: DsButtonSize.small,
          expand: false,
        ),
    ];
    final actionBar = actions.isEmpty
        ? null
        : OverflowBar(
            spacing: DsSpacing.spacing8,
            overflowSpacing: DsSpacing.spacing8,
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            children: actions,
          );

    final Widget content;
    if (message == null) {
      // Content=Title: one row; the actions move under the title when both
      // do not fit.
      content = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: DsSize.buttonMedium),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            DsSpacing.spacing16,
            DsSpacing.spacing4,
            DsSpacing.spacing4,
            DsSpacing.spacing4,
          ),
          child: Row(
            spacing: DsSpacing.spacing12,
            children: [
              ?iconBadge,
              Expanded(
                child: actions.isEmpty
                    ? titleText
                    : DsBannerTitleLayout(
                        title: titleText,
                        actions: OverflowBar(
                          spacing: DsSpacing.spacing8,
                          overflowSpacing: DsSpacing.spacing8,
                          overflowAlignment: OverflowBarAlignment.end,
                          children: actions,
                        ),
                        spacing: DsSpacing.spacing12,
                        runSpacing: DsSpacing.spacing8,
                      ),
              ),
              ?close,
            ],
          ),
        ),
      );
    } else {
      content = Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          DsSpacing.spacing16,
          DsSpacing.spacing12,
          DsSpacing.spacing4,
          DsSpacing.spacing4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: DsSpacing.spacing12,
                bottom: DsSpacing.spacing8,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: DsSpacing.spacing12,
                children: [
                  ?iconBadge,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        titleText,
                        Text(
                          message,
                          style: text.bodyMedium?.copyWith(
                            color: onBackground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?close,
                ],
              ),
            ),
            ?actionBar,
          ],
        ),
      );
    }

    final inline = layout == DsBannerLayout.inline;
    return DsFiniteWidth(
      fallback: DsSize.bannerDefaultWidth,
      child: Semantics(
        container: true,
        role: tone.alert ? SemanticsRole.alert : SemanticsRole.status,
        // Android and iOS announce live regions, not roles; the role and
        // the live region must sit on separate nodes.
        child: Semantics(
          container: true,
          liveRegion: true,
          child: ClipRRect(
            borderRadius: inline ? DsShape.radiusLarge : DsShape.radiusNone,
            child: ColoredBox(
              color: background,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
