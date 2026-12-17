import 'dart:math' as math;

import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/desktop/layout/internal/ds_resize_handle.dart';
import 'package:design_system/src/desktop/layout/internal/ds_resize_row.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The edge of a `DsResizablePanel` that carries its resize handle.
enum DsPanelResizeEdge {
  /// Not resizable: the panel fills its parent's width.
  none,

  /// The handle sits before the panel (left in LTR); dragging it toward
  /// the start widens the panel.
  start,

  /// The handle sits after the panel (right in LTR); dragging it toward
  /// the end widens the panel.
  end,
}

/// `Desktop/ResizablePanel` of page `02 — Base · Desktop`: a titled panel
/// whose content collapses, optionally resizable at one edge.
///
/// Column padding 16, gap 8, Corner/Medium on `Surface` with a 1 dp
/// `Outline Variant` border: the header row — the [title] (`title/medium`
/// `On Surface`) and a 20 dp `Arrow Forward` pointing to the end while
/// collapsed and turned down while [expanded] — then [child] (Figma
/// `Content`, `body/medium` `On Surface` unless it sets its own style)
/// while [expanded]. The header is a button: a tap, Enter or Space reports
/// the new state to [onExpandedChanged]; hover and press lay `On Surface`
/// at 8 % / 10 % over the panel and keyboard focus draws the 2 dp
/// `Primary` ring (Figma `Interaction`). A null [onExpandedChanged] leaves
/// the header inert. The content opens with a size animation (none under
/// reduced motion).
///
/// With [resizeEdge] `none` the panel fills its parent's width (480 inside
/// an unbounded row). With `start` or `end` it starts [width] wide and a
/// 24 dp resize handle sits on that edge: dragging it, or ← / → (16 dp,
/// mirrored in RTL), Home and End with keyboard focus on it, change the
/// width within [minWidth], [maxWidth] and the parent's width;
/// [onWidthChanged] reports it. The handle is announced as a slider named
/// "Resize [title]" with the width in dp.
class DsResizablePanel extends StatefulWidget {
  const DsResizablePanel({
    required this.title,
    required this.child,
    this.expanded = true,
    this.onExpandedChanged,
    this.resizeEdge = DsPanelResizeEdge.none,
    this.width = DsSize.resizablePanelDefaultWidth,
    this.minWidth = DsSize.resizablePanelMinWidth,
    this.maxWidth = double.infinity,
    this.onWidthChanged,
    super.key,
  }) : assert(
         minWidth >= 0 && maxWidth >= minWidth,
         'widths run from 0 and maxWidth is at least minWidth',
       );

  /// Figma `Title`.
  final String title;

  /// Figma `Content`.
  final Widget child;

  /// Figma `Expansion`.
  final bool expanded;

  final ValueChanged<bool>? onExpandedChanged;

  final DsPanelResizeEdge resizeEdge;

  /// Initial width of a resizable panel; a new value resets it.
  final double width;

  final double minWidth;
  final double maxWidth;

  final ValueChanged<double>? onWidthChanged;

  @override
  State<DsResizablePanel> createState() => _DsResizablePanelState();
}

class _DsResizablePanelState extends State<DsResizablePanel> {
  late double _width = widget.width;

  @override
  void didUpdateWidget(DsResizablePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.width != widget.width) _width = widget.width;
  }

  void _setWidth(double width) {
    if (width == _width) return;
    setState(() => _width = width);
    widget.onWidthChanged?.call(width);
  }

  @override
  Widget build(BuildContext context) {
    final panel = _Panel(
      title: widget.title,
      expanded: widget.expanded,
      onExpandedChanged: widget.onExpandedChanged,
      child: widget.child,
    );
    final edge = widget.resizeEdge;
    if (edge == DsPanelResizeEdge.none) {
      return DsFiniteWidth(
        fallback: DsSize.resizablePanelDefaultWidth,
        child: panel,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded = constraints.hasBoundedWidth;
        final room = bounded
            ? constraints.maxWidth - DsSize.resizeHandle
            : widget.maxWidth.isFinite
            ? widget.maxWidth
            : math.max(
                DsSize.resizablePanelUnboundedMaxWidth,
                widget.minWidth,
              );
        final max = math.max<double>(0, math.min(widget.maxWidth, room));
        final min = math.min(widget.minWidth, max);
        final width = _width.clamp(min, max);
        final start = edge == DsPanelResizeEdge.start;
        final handle = DsResizeHandle(
          semanticLabel: context.designL10n.resizablePanelResize(
            widget.title,
          ),
          value: width,
          min: min,
          max: max,
          growsTowardEnd: !start,
          onChanged: _setWidth,
        );
        // Handle and panel in reading order; the handle spans the panel's
        // height. A start-edge panel sits at the end of a bounded row, so it
        // grows toward the start under the pointer.
        final row = DsResizeRow(
          widths: start
              ? [DsSize.resizeHandle, width]
              : [width, DsSize.resizeHandle],
          stretchIndex: start ? 0 : 1,
          children: start ? [handle, panel] : [panel, handle],
        );
        return start && bounded
            ? Align(alignment: AlignmentDirectional.topEnd, child: row)
            : row;
      },
    );
  }
}

/// The panel surface with its header button and collapsible content.
class _Panel extends StatefulWidget {
  const _Panel({
    required this.title,
    required this.expanded,
    required this.onExpandedChanged,
    required this.child,
  });

  final String title;
  final bool expanded;
  final ValueChanged<bool>? onExpandedChanged;
  final Widget child;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> with SingleTickerProviderStateMixin {
  late final AnimationController _expansion = AnimationController(
    vsync: this,
    duration: DsMotion.durationMedium,
    value: widget.expanded ? 1 : 0,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _expansion,
    curve: DsMotion.easingStandard,
  );
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onExpandedChanged != null;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void didUpdateWidget(_Panel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _hovered = false;
      _pressed = false;
    }
    if (oldWidget.expanded == widget.expanded) return;
    final target = widget.expanded ? 1.0 : 0.0;
    if (context.dsReduceMotion) {
      _expansion.value = target;
    } else {
      _expansion.animateTo(target);
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    _curve.dispose();
    _expansion.dispose();
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused) setState(() {});
  }

  void _toggle() => widget.onExpandedChanged?.call(!widget.expanded);

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_enabled || event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      _toggle();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final enabled = _enabled;
    final reduceMotion = context.dsReduceMotion;
    final duration = reduceMotion
        ? DsMotion.durationReduced
        : DsMotion.durationMedium;
    final showRing =
        enabled &&
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final layer = !enabled
        ? null
        : _pressed
        ? DsState.pressed
        : _hovered
        ? DsState.hover
        : null;

    final header = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      expanded: widget.expanded,
      child: Focus(
        canRequestFocus: enabled,
        skipTraversal: !enabled,
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: _onKey,
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) {
            if (enabled) setState(() => _hovered = true);
          },
          onExit: (_) => setState(() {
            _hovered = false;
            _pressed = false;
          }),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: enabled ? (_) => _setPressed(true) : null,
            onTapUp: enabled ? (_) => _setPressed(false) : null,
            onTapCancel: enabled ? () => _setPressed(false) : null,
            onTap: enabled ? _toggle : null,
            child: _Header(
              title: widget.title,
              expanded: widget.expanded,
              duration: duration,
            ),
          ),
        ),
      ),
    );

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        color: layer == null ? null : colors.onSurface.withValues(alpha: layer),
        shape: DsShape.shapeMedium.copyWith(
          side: showRing
              ? context.dsElevations.focusIndicator.copyWith(
                  color: colors.primary,
                )
              : BorderSide.none,
        ),
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.surface,
          shape: DsShape.shapeMedium.copyWith(
            side: BorderSide(color: colors.outlineVariant),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing16),
          // Under a bounded height (a split pane) long content scrolls.
          child: LayoutBuilder(
            builder: (context, constraints) => _Body(
              header: header,
              scroll: constraints.hasBoundedHeight,
              content: ExcludeFocus(
                excluding: !widget.expanded,
                child: ExcludeSemantics(
                  excluding: !widget.expanded,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: DsSpacing.spacing8,
                    ),
                    child: DefaultTextStyle.merge(
                      style: context.dsText.bodyMedium?.copyWith(
                        color: colors.onSurface,
                      ),
                      child: widget.child,
                    ),
                  ),
                ),
              ),
              animation: _curve,
              open: _expansion,
            ),
          ),
        ),
      ),
    );
  }
}

/// The header above the collapsible [content]: the content is clipped to
/// [animation]'s share of its height, leaves the tree once [open] is 0, and
/// scrolls when [scroll] (a bounded height) is set.
class _Body extends StatelessWidget {
  const _Body({
    required this.header,
    required this.scroll,
    required this.content,
    required this.animation,
    required this.open,
  });

  final Widget header;
  final bool scroll;
  final Widget content;
  final Animation<double> animation;
  final Animation<double> open;

  @override
  Widget build(BuildContext context) {
    final collapsible = AnimatedBuilder(
      animation: animation,
      builder: (context, child) => open.value == 0
          ? const SizedBox.shrink()
          : ClipRect(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: animation.value,
                child: child,
              ),
            ),
      child: scroll ? SingleChildScrollView(child: content) : content,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        if (scroll) Flexible(child: collapsible) else collapsible,
      ],
    );
  }
}

/// `Panel header`: the title filling the row and the 20 dp `Arrow
/// Forward`, gap 8; the arrow points to the end while collapsed and turns
/// a quarter toward the bottom when expanded.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.expanded,
    required this.duration,
  });

  final String title;
  final bool expanded;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Clockwise in LTR (→ to ↓); the mirrored arrow (←) turns the other
    // way to point down.
    final quarter = rtl ? -0.25 : 0.25;
    return Row(
      spacing: DsSpacing.spacing8,
      children: [
        Expanded(
          child: Text(
            title,
            style: context.dsText.titleMedium?.copyWith(
              color: colors.onSurface,
            ),
          ),
        ),
        AnimatedRotation(
          turns: expanded ? quarter : 0,
          duration: duration,
          curve: DsMotion.easingStandard,
          child: Transform.flip(
            flipX: rtl,
            child: DsIcon(
              DsIcons.arrowForward,
              size: DsSize.accordionArrow,
              color: colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
