import 'package:design_system/src/common/overlays/ds_popover_placement.dart';
import 'package:design_system/src/common/overlays/internal/ds_general_route.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_header.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_scope.dart';
import 'package:design_system/src/common/overlays/internal/ds_popover_arrow_painter.dart';
import 'package:design_system/src/common/overlays/internal/ds_popover_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Popover`: a non-modal surface beside its anchor —
/// `Surface Container Low`, 1 dp `Outline Variant`, `Elevation/2`,
/// Corner/Large, padding 16, gap 12, an optional header (title and close)
/// and the content, which scrolls when the window is short.
///
/// This widget is the surface; [DsPopover.show] opens it anchored to a
/// widget with the optional 16 × 8 pointer. [padded] false drops the
/// padding for content that brings its own (Figma: menus and pickers in a
/// popover use padding 0, no header, no arrow).
class DsPopover extends StatelessWidget {
  const DsPopover({
    required this.child,
    this.title,
    this.onClose,
    this.padded = true,
    super.key,
  });

  /// Figma `Content`.
  final Widget child;

  /// Figma `Title`; null is `Show Header=false`.
  final String? title;

  /// The header's close button; null hides it.
  final VoidCallback? onClose;

  final bool padded;

  /// Opens a popover beside the widget of [anchorContext] and completes
  /// with the value it is closed with (null for a tap outside or Escape).
  ///
  /// The popover opens on the [placement] side and flips when the window
  /// has no room there; it stays 8 dp inside the safe area. Focus moves
  /// into the popover and returns to the anchor when it closes. A title
  /// adds a header with a close button. [alignEnd] lines the popover's end
  /// edge up with the anchor's (Figma: the list of a picker row) instead
  /// of centring it, above or below the anchor.
  static Future<T?> show<T>(
    BuildContext anchorContext, {
    required WidgetBuilder builder,
    String? title,
    DsPopoverPlacement placement = DsPopoverPlacement.bottom,
    bool showArrow = true,
    bool padded = true,
    bool alignEnd = false,
  }) {
    final navigator = Navigator.of(anchorContext, rootNavigator: true);
    final anchor = _anchorRect(anchorContext, navigator);
    // General dialogs do not carry the opener's theme like showDialog does.
    final themes = InheritedTheme.capture(
      from: anchorContext,
      to: navigator.context,
    );
    return navigator.push<T>(
      DsGeneralRoute<T>(
        barrierLabel: MaterialLocalizations.of(
          anchorContext,
        ).modalBarrierDismissLabel,
        barrierColor: anchorContext.dsColors.scrim.withValues(alpha: 0),
        transitionDuration: DsOverlayMotion.duration(anchorContext),
        exitDuration: DsOverlayMotion.exitDuration(
          anchorContext,
        ),
        transitionBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        pageBuilder: (context, _, _) => DsOverlayInherit(
          opener: anchorContext,
          themes: themes,
          child: _AnchoredPopover(
            anchorContext: anchorContext,
            navigator: navigator,
            fallbackAnchor: anchor,
            placement: placement,
            showArrow: showArrow,
            alignEnd: alignEnd,
            // Built under the route's overlay scope, so close finds it.
            popover: Builder(
              builder: (scoped) => DsPopover(
                title: title,
                onClose: title == null
                    ? null
                    : () => DsOverlayRoute.close<T>(scoped),
                padded: padded,
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The anchor's box in the coordinates of the navigator's overlay; the
  /// centre of the overlay when the anchor has no size.
  static Rect? _anchorRect(BuildContext context, NavigatorState navigator) {
    final overlay = navigator.overlay?.context.findRenderObject();
    final box = context.findRenderObject();
    if (overlay is! RenderBox || box is! RenderBox || !box.hasSize) {
      return null;
    }
    return MatrixUtils.transformRect(
      box.getTransformTo(overlay),
      Offset.zero & box.size,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final title = this.title;
    final content = Flexible(child: SingleChildScrollView(child: child));

    return DsOverlayClaim(
      child: Semantics(
        scopesRoute: true,
        namesRoute: title != null,
        explicitChildNodes: true,
        label: title,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: padded ? DsSize.popoverMaxWidth : DsSize.menuMaxWidth,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: DsShape.radiusLarge,
                side: BorderSide(color: scheme.outlineVariant),
              ),
              shadows: context.dsElevations.level2,
            ),
            child: Material(
              type: MaterialType.transparency,
              shape: DsShape.shapeLarge,
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: EdgeInsets.all(
                  padded ? DsSpacing.spacing16 : DsSpacing.spacing0,
                ),
                // Hugs the content up to the maximum width.
                child: IntrinsicWidth(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: DsSpacing.spacing12,
                    children: [
                      if (title != null)
                        DsOverlayHeader(
                          title: title,
                          style: context.dsText.titleMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                          gap: DsSpacing.spacing8,
                          onClose: onClose,
                        ),
                      content,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The popover route's page: the surface and its pointer placed beside
/// the anchor within the safe area.
class _AnchoredPopover extends StatefulWidget {
  const _AnchoredPopover({
    required this.anchorContext,
    required this.navigator,
    required this.fallbackAnchor,
    required this.placement,
    required this.showArrow,
    required this.alignEnd,
    required this.popover,
  });

  /// Re-measured after every frame (window resize, keyboard, rotation) so
  /// the popover follows its anchor; [fallbackAnchor] once it is gone.
  final BuildContext anchorContext;
  final NavigatorState navigator;
  final Rect? fallbackAnchor;
  final DsPopoverPlacement placement;
  final bool showArrow;
  final bool alignEnd;
  final Widget popover;

  @override
  State<_AnchoredPopover> createState() => _AnchoredPopoverState();
}

class _AnchoredPopoverState extends State<_AnchoredPopover> {
  late Rect? _anchor = widget.fallbackAnchor;

  Rect? _measure() => widget.anchorContext.mounted
      ? DsPopover._anchorRect(widget.anchorContext, widget.navigator)
      : null;

  /// The anchor is laid out after this route is built, so a change is only
  /// visible after the frame: re-measure then and rebuild if it moved.
  void _followAnchor(Duration _) {
    if (!mounted) return;
    final measured = _measure();
    if (measured != null && measured != _anchor) {
      setState(() => _anchor = measured);
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_followAnchor);
    final size = MediaQuery.sizeOf(context);
    final bounds = MediaQuery.paddingOf(context)
        .add(MediaQuery.viewInsetsOf(context))
        .add(const EdgeInsets.all(DsSpacing.spacing8))
        .resolve(Directionality.of(context))
        .deflateRect(Offset.zero & size);
    final anchor =
        _anchor ?? Rect.fromCenter(center: bounds.center, width: 0, height: 0);
    final color = context.dsColors.surfaceContainerLow;

    return CustomMultiChildLayout(
      delegate: DsPopoverLayout(
        anchor: anchor,
        bounds: bounds,
        placement: widget.placement,
        textDirection: Directionality.of(context),
        arrow: widget.showArrow,
        alignEnd: widget.alignEnd,
        gap: DsSpacing.spacing4,
      ),
      children: [
        LayoutId(id: DsPopoverSlot.surface, child: widget.popover),
        if (widget.showArrow)
          for (final (slot, direction) in const [
            (DsPopoverSlot.arrowUp, AxisDirection.up),
            (DsPopoverSlot.arrowDown, AxisDirection.down),
            (DsPopoverSlot.arrowLeft, AxisDirection.left),
            (DsPopoverSlot.arrowRight, AxisDirection.right),
          ])
            LayoutId(
              id: slot,
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: DsPopoverArrowPainter(
                    direction: direction,
                    color: color,
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
