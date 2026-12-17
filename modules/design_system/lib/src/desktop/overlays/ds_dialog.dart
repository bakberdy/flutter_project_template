import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/overlays/ds_overlay_action.dart';
import 'package:design_system/src/common/overlays/ds_overlay_tone.dart';
import 'package:design_system/src/common/overlays/internal/ds_dialog_frame.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_action_button.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_focus_keeper.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_header.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_icon_badge.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_scope.dart';
import 'package:design_system/src/desktop/overlays/internal/ds_dialog_actions.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Desktop/Dialog`.
enum DsDialogType {
  /// Header with close, a content slot and actions on `Surface`, at most
  /// 560 wide.
  standard,

  /// A centred icon badge, title and description on `Surface Container
  /// Lowest`, at most 400 wide: confirmations and results.
  alert,
}

/// Figma property `Length` of `Desktop/Dialog`.
enum DsDialogLength {
  /// Hugs its content; the content scrolls only when the window is short.
  short,

  /// Takes the window height; the content scrolls between the fixed header
  /// and actions.
  long,
}

/// `Desktop/Dialog`: a modal panel in the centre of the window over a
/// scrim — Corner/Extra-large, padding 24, gap 24, at least 280 wide.
///
/// Standard: `headline/small` title with an optional close, [description]
/// and the [child] slot, then the actions. Alert: icon badge, centred title
/// and description, optional slot. Actions are Medium: Outlined secondary
/// at the start, Primary at the end, equal widths; when a label does not
/// fit they stack over the full width with the primary on top. A
/// destructive primary action is `Tone=Destructive`. Actions close the
/// dialog with their value. Open it with [DsDialog.show]; the panel
/// itself has no route and can be shown inline.
class DsDialog<T> extends StatelessWidget {
  const DsDialog({
    required this.title,
    this.description,
    this.child,
    this.type = DsDialogType.standard,
    this.tone = DsOverlayTone.info,
    this.length = DsDialogLength.short,
    this.showIcon = true,
    this.showClose,
    this.onClose,
    this.scrollable = true,
    this.primaryAction,
    this.secondaryAction,
    super.key,
  }) : assert(title != '', 'A dialog needs a title'),
       assert(
         secondaryAction == null || primaryAction != null,
         'A secondary action needs a primary action',
       ),
       assert(
         scrollable ||
             (length == DsDialogLength.long && type == DsDialogType.standard),
         'Only a long Standard dialog hands its content the height to '
         'scroll itself',
       );

  /// Figma `Title`.
  final String title;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// Figma `Content` (Standard) or `Slot` (Alert).
  final Widget? child;

  final DsDialogType type;

  /// Figma `Tone` of the Alert type (its icon badge). A destructive
  /// Standard dialog is a destructive [primaryAction].
  final DsOverlayTone tone;

  final DsDialogLength length;

  /// Figma `Show Icon` of the Alert type.
  final bool showIcon;

  /// Figma `Show Close`; null shows it on Standard dialogs only.
  final bool? showClose;

  /// What the close control does instead of closing the dialog, for a form
  /// that asks before it is left.
  final VoidCallback? onClose;

  /// False (Long Standard only) gives [child] the remaining height instead of a
  /// scroll view, for content that scrolls itself (a list, a form).
  final bool scrollable;

  /// Figma `Primary Action`; null with [secondaryAction] null is
  /// `Show Actions=false`.
  final DsOverlayAction<T>? primaryAction;

  /// Figma `Secondary Action`.
  final DsOverlayAction<T>? secondaryAction;

  /// Opens the dialog from [builder] above a scrim and completes with the
  /// value of the action that closed it (null for close, the scrim, Escape
  /// or back).
  ///
  /// [dismissible] false keeps it open on the scrim, Escape and back. Focus
  /// moves into the dialog, stays there and returns to the opener when it
  /// closes. [maxWidth] defaults to 560 (Standard); pass
  /// `DsSize.dialogAlertMaxWidth` for an alert.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool dismissible = true,
    double maxWidth = DsSize.dialogMaxWidth,
    bool useRootNavigator = true,
  }) {
    final opener = context;
    return showDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      useRootNavigator: useRootNavigator,
      animationStyle: DsOverlayMotion.style(context),
      builder: (context) => DsOverlayInherit(
        opener: opener,
        child: PopScope(
          canPop: dismissible,
          child: DsOverlayFocusKeeper(
            child: DsDialogFrame(
              minWidth: DsSize.dialogMinWidth,
              maxWidth: maxWidth,
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The route this panel owns; null inline or nested in another panel.
    final owned = DsOverlayScope.routeFor(context);
    final scheme = context.dsColors;
    final text = context.dsText;
    final alert = type == DsDialogType.alert;
    final description = this.description;
    final child = this.child;
    final primaryAction = this.primaryAction;
    final secondaryAction = this.secondaryAction;
    final closable = showClose ?? !alert;
    final long = length == DsDialogLength.long;

    final heading = alert
        ? Padding(
            padding: const EdgeInsets.only(top: DsSpacing.spacing8),
            child: Column(
              spacing: DsSpacing.spacing16,
              children: [
                if (showIcon) DsOverlayIconBadge(tone: tone),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: DsSpacing.spacing8,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: text.headlineSmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    if (description != null)
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          )
        : DsOverlayHeader(
            title: title,
            style: text.headlineSmall?.copyWith(color: scheme.onSurface),
            gap: DsSpacing.spacing16,
            onClose: closable
                ? onClose ?? () => DsOverlayRoute.closeRoute<T>(owned)
                : null,
          );

    final body = !scrollable
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing16,
            children: [
              if (description != null)
                Text(
                  description,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              if (child != null) Expanded(child: child),
            ],
          )
        : SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: alert ? DsSpacing.spacing24 : DsSpacing.spacing16,
              children: [
                // A short dialog scrolls as a whole when the window is
                // short (large text); a long one keeps its header fixed.
                if (alert)
                  heading
                else if (!long)
                  // 8 + the 16 gap: Figma's 24 under the header.
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: DsSpacing.spacing8,
                    ),
                    child: heading,
                  ),
                if (!alert && description != null)
                  Text(
                    description,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ?child,
              ],
            ),
          );

    return DsOverlayClaim(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Material(
          color: alert ? scheme.surfaceContainerLowest : scheme.surface,
          shape: DsShape.shapeExtraLarge,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(DsSpacing.spacing24),
            child: Column(
              mainAxisSize: long ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing24,
              children: [
                if (!alert && long) heading,
                if (long) Expanded(child: body) else Flexible(child: body),
                if (primaryAction != null)
                  DsDialogActions(
                    gap: DsSpacing.spacing12,
                    primary: DsOverlayActionButton<T>(
                      action: primaryAction,
                      type: DsButtonType.primary,
                    ),
                    secondary: secondaryAction == null
                        ? null
                        : DsOverlayActionButton<T>(
                            action: secondaryAction,
                            type: DsButtonType.outlined,
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
