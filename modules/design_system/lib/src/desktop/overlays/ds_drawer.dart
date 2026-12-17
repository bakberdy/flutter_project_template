import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/feedback/ds_progress.dart';
import 'package:design_system/src/common/overlays/ds_overlay_action.dart';
import 'package:design_system/src/common/overlays/internal/ds_general_route.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_action_button.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_header.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_scope.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Desktop/Drawer`: a modal side panel at the end edge of the window,
/// 480 wide (the window width at most) and as high as the window, on
/// `Surface` — a fixed header (`headline/small` title, close), the content
/// that fills and scrolls, and up to two Medium actions stacked over the
/// full width (Primary, then Outlined).
///
/// [loading] (Figma `Status=Loading`) shows an indeterminate linear
/// progress instead of the content and disables the primary action; an
/// error state is a `DsStateView` passed as [child]. Open it with
/// [DsDrawer.show]; the panel itself has no route.
class DsDrawer<T> extends StatelessWidget {
  const DsDrawer({
    required this.title,
    required this.child,
    this.loading = false,
    this.showClose = true,
    this.scrollable = true,
    this.primaryAction,
    this.secondaryAction,
    super.key,
  }) : assert(title != '', 'A drawer needs a title'),
       assert(
         secondaryAction == null || primaryAction != null,
         'A secondary action needs a primary action',
       );

  /// Figma `Title`.
  final String title;

  /// Figma `Content`.
  final Widget child;

  final bool loading;

  /// Figma `Show Close`.
  final bool showClose;

  /// False gives [child] the content height instead of a scroll view, for
  /// content that scrolls itself (a list, a form).
  final bool scrollable;

  /// Figma `Primary` action; null with [secondaryAction] null is
  /// `Show Actions=false`.
  final DsOverlayAction<T>? primaryAction;
  final DsOverlayAction<T>? secondaryAction;

  /// Opens the drawer from [builder]: it slides in from the end edge (the
  /// left in right-to-left text) over a scrim and completes with the value
  /// of the action that closed it (null for close, the scrim, Escape or
  /// back). [dismissible] false keeps it open on the scrim, Escape and
  /// back. Focus moves into the drawer and returns to the opener.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool dismissible = true,
    bool useRootNavigator = true,
  }) {
    final opener = context;
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    // A general route does not carry the opener's theme like showDialog.
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    // Slide and edge follow the opener's direction, not the navigator's.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return navigator.push<T>(
      DsGeneralRoute<T>(
        barrierDismissible: dismissible,
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        barrierColor: context.dsColors.scrim.withValues(
          alpha: DsState.overlayScrim,
        ),
        transitionDuration: DsOverlayMotion.duration(context),
        exitDuration: DsOverlayMotion.exitDuration(context),
        transitionBuilder: (context, animation, _, child) => SlideTransition(
          position: Tween(begin: Offset(rtl ? -1 : 1, 0), end: Offset.zero)
              .animate(
                CurvedAnimation(
                  parent: animation,
                  curve: DsMotion.easingEnter,
                  reverseCurve: DsMotion.easingExit,
                ),
              ),
          child: child,
        ),
        pageBuilder: (context, _, _) => DsOverlayInherit(
          opener: opener,
          themes: themes,
          child: PopScope(
            canPop: dismissible,
            child: Align(
              alignment: rtl ? Alignment.centerLeft : Alignment.centerRight,
              // 480 wide, or the whole window when it is narrower.
              child: SizedBox(
                width: DsSize.drawerWidth,
                child: Builder(builder: builder),
              ),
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
    final primaryAction = this.primaryAction;
    final secondaryAction = this.secondaryAction;
    final padding = MediaQuery.paddingOf(context);

    return DsOverlayClaim(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Material(
          color: scheme.surface,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              DsSpacing.spacing24,
              DsSpacing.spacing24 + padding.top,
              DsSpacing.spacing24,
              DsSpacing.spacing24 + padding.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing24,
              children: [
                DsOverlayHeader(
                  title: title,
                  style: context.dsText.headlineSmall?.copyWith(
                    color: scheme.onSurface,
                  ),
                  gap: DsSpacing.spacing16,
                  onClose: showClose
                      ? () => DsOverlayRoute.closeRoute<T>(owned)
                      : null,
                ),
                Expanded(
                  child: loading
                      ? const Align(
                          alignment: Alignment.topCenter,
                          child: DsProgress(),
                        )
                      : scrollable
                      ? SingleChildScrollView(child: child)
                      : child,
                ),
                if (primaryAction != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: DsSpacing.spacing12,
                    children: [
                      DsOverlayActionButton<T>(
                        action: loading
                            ? DsOverlayAction<T>(
                                label: primaryAction.label,
                                enabled: false,
                                destructive: primaryAction.destructive,
                              )
                            : primaryAction,
                        type: DsButtonType.primary,
                      ),
                      if (secondaryAction != null)
                        DsOverlayActionButton<T>(
                          action: secondaryAction,
                          type: DsButtonType.outlined,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
