import 'dart:async';

import 'package:design_system/src/common/overlays/ds_popover_placement.dart';
import 'package:design_system/src/common/overlays/internal/ds_popover_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Desktop/Tooltip`: a plain-text label for [child], usually an icon
/// button — `Inverse Surface`, Corner/Small, padding 8 · 12, `body/small`
/// in `Inverse On Surface`, 64–320 wide and wrapping.
///
/// It shows after a short wait while the pointer is over [child], while
/// [child] has keyboard focus, and for 1.5 s after a long press on touch.
/// It stays open while the pointer is over the bubble; Escape hides it
/// wherever focus is; an empty message hides it. It opens above [child]
/// (below when there is no room), clamped to the window. The tooltip never
/// carries critical information: [child] keeps its own accessible name
/// and [message] is added to it as the tooltip of its semantics.
class DsTooltip extends StatefulWidget {
  const DsTooltip({
    required this.message,
    required this.child,
    this.excludeFromSemantics = false,
    super.key,
  });

  /// Figma `Text`. An empty message shows nothing.
  final String message;

  final Widget child;

  /// Leaves [message] out of the semantics, for a [child] whose accessible
  /// name already says the same (an icon-only navigation item).
  final bool excludeFromSemantics;

  @override
  State<DsTooltip> createState() => _DsTooltipState();
}

class _DsTooltipState extends State<DsTooltip> {
  final OverlayPortalController _portal = OverlayPortalController();
  Timer? _timer;
  bool _hovered = false;
  bool _bubbleHovered = false;
  bool _focused = false;

  @override
  void didUpdateWidget(DsTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The overlay cannot be hidden while building; it draws nothing
    // meanwhile.
    if (widget.message.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.message.isEmpty) _hide();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  void _show() {
    _timer?.cancel();
    if (widget.message.isEmpty || _portal.isShowing) return;
    _portal.show();
    // Escape dismisses it wherever focus is (WCAG 1.4.13).
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  void _hide() {
    _timer?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    if (_portal.isShowing) _portal.hide();
  }

  /// Hides unless the pointer or focus still holds the tooltip; the short
  /// delay lets the pointer move from the trigger onto the bubble.
  void _hideSoon() {
    _timer?.cancel();
    _timer = Timer(DsMotion.durationShort, () {
      if (!_hovered && !_bubbleHovered && !_focused) _hide();
    });
  }

  void _onEnter(PointerEnterEvent _) {
    _hovered = true;
    _timer?.cancel();
    if (_portal.isShowing) return;
    _timer = Timer(DsMotion.tooltipWait, _show);
  }

  void _onExit(PointerExitEvent _) {
    _hovered = false;
    _hideSoon();
  }

  void _onBubbleHover(bool hovered) {
    _bubbleHovered = hovered;
    if (hovered) {
      _timer?.cancel();
    } else {
      _hideSoon();
    }
  }

  void _onFocusChange(bool focused) {
    _focused = focused;
    if (focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional) {
      _show();
    } else if (!focused && !_hovered && !_bubbleHovered) {
      _hide();
    }
  }

  void _onLongPress() {
    _show();
    _timer = Timer(DsMotion.tooltipDisplay, _hide);
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _portal.isShowing) {
      _hide();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => OverlayPortal.overlayChildLayoutBuilder(
    controller: _portal,
    overlayChildBuilder: (context, info) => widget.message.isEmpty
        ? const SizedBox.shrink()
        : _TooltipBubble(
            info: info,
            message: widget.message,
            onHover: _onBubbleHover,
          ),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: _onFocusChange,
      child: MouseRegion(
        onEnter: _onEnter,
        onExit: _onExit,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onLongPress: _onLongPress,
          child: widget.excludeFromSemantics
              ? widget.child
              : Semantics(tooltip: widget.message, child: widget.child),
        ),
      ),
    ),
  );
}

/// The tooltip surface placed above (or below) its trigger.
class _TooltipBubble extends StatelessWidget {
  const _TooltipBubble({
    required this.info,
    required this.message,
    required this.onHover,
  });

  final OverlayChildLayoutInfo info;
  final String message;

  /// The pointer entered (true) or left (false) the bubble: it stays open
  /// while hovered, so its text can be read and selected by eye.
  final ValueChanged<bool> onHover;

  @override
  Widget build(BuildContext context) {
    final transform = info.childPaintTransform;
    if (transform.determinant() == 0) return const SizedBox.shrink();
    final scheme = context.dsColors;
    final bounds = MediaQuery.paddingOf(context)
        .add(const EdgeInsets.all(DsSpacing.spacing8))
        .resolve(Directionality.of(context))
        .deflateRect(Offset.zero & info.overlaySize);

    return ExcludeSemantics(
      child: CustomMultiChildLayout(
        delegate: DsPopoverLayout(
          anchor: MatrixUtils.transformRect(
            transform,
            Offset.zero & info.childSize,
          ),
          bounds: bounds,
          placement: DsPopoverPlacement.top,
          textDirection: Directionality.of(context),
          arrow: false,
          gap: DsSpacing.spacing4,
        ),
        children: [
          LayoutId(
            id: DsPopoverSlot.surface,
            child: MouseRegion(
              onEnter: (_) => onHover(true),
              onExit: (_) => onHover(false),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: DsSize.tooltipMinWidth,
                  maxWidth: DsSize.tooltipMaxWidth,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.inverseSurface,
                    borderRadius: DsShape.radiusSmall,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DsSpacing.spacing12,
                      vertical: DsSpacing.spacing8,
                    ),
                    child: Text(
                      message,
                      style: context.dsText.bodySmall?.copyWith(
                        color: scheme.onInverseSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
