import 'dart:ui' show SemanticsRole;

import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The vertical resize handle of `Desktop/SplitPane` and a resizable
/// `Desktop/ResizablePanel`: a target `DsSize.resizeHandle` wide filling
/// the height with a 2 × 48 Corner/Full `Outline` grip in the middle.
///
/// The owner keeps the size; the handle reports the new one, already
/// clamped to [min]–[max] (both finite), through [onChanged]:
/// - Drag: the size at the drag start plus the whole pointer offset since
///   then, so the handle stays under the pointer after hitting a limit and
///   however many updates arrive per frame. With [growsTowardEnd] the size
///   grows when the handle moves toward the end of the reading direction
///   (a split's leading pane, a panel resized at its end edge), otherwise
///   toward the start; RTL is taken into account.
/// - Keyboard focus: ← / → by `DsSize.resizeKeyboardStep` (moving the
///   handle that way), Home to [min], End to [max]; keys that change
///   nothing are ignored.
/// - Screen readers: a slider named [semanticLabel] with increase /
///   decrease actions. Every value (current, min, max, increased,
///   decreased) is a plain number in one unit — percent of [percentOf] when
///   it is positive, dp otherwise — so web ARIA gets numeric values.
///
/// Hover and drag lay `On Surface` at 8 % / 10 % over the target (the design-system
/// state layers; Figma draws the grip only); keyboard focus draws the 2 dp
/// `Primary` ring. With [max] not above [min] nothing can change: the grip
/// stays, but the handle takes no focus, input, cursor or semantics.
class DsResizeHandle extends StatefulWidget {
  const DsResizeHandle({
    required this.semanticLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.growsTowardEnd = true,
    this.percentOf,
    super.key,
  });

  final String semanticLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final bool growsTowardEnd;

  /// Announces the values in percent of this size instead of dp.
  final double? percentOf;

  @override
  State<DsResizeHandle> createState() => _DsResizeHandleState();
}

class _DsResizeHandleState extends State<DsResizeHandle> {
  bool _focused = false;
  bool _hovered = false;
  bool _dragging = false;

  /// The size at the drag start and the pointer offset since then.
  double _dragStart = 0;
  double _dragOffset = 0;

  /// The last size reported, until the owner rebuilds with it, so several
  /// keys in one frame add up.
  double? _reported;

  bool get _enabled => widget.max > widget.min;

  double get _current => _reported ?? widget.value;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void didUpdateWidget(DsResizeHandle oldWidget) {
    super.didUpdateWidget(oldWidget);
    _reported = null;
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused) setState(() {});
  }

  double _clamp(double size) => size.clamp(widget.min, widget.max);

  /// Reports [size] (clamped) when it differs from the current size.
  bool _report(double size) {
    final next = _clamp(size);
    if (next == _clamp(_current)) return false;
    _reported = next;
    widget.onChanged(next);
    return true;
  }

  /// The size change for a handle movement of [dx] (positive = right).
  double _growthFor(double dx) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final towardEnd = rtl ? -dx : dx;
    return widget.growsTowardEnd ? towardEnd : -towardEnd;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final double? target;
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      final step = key == LogicalKeyboardKey.arrowRight
          ? DsSize.resizeKeyboardStep
          : -DsSize.resizeKeyboardStep;
      target = _current + _growthFor(step);
    } else if (key == LogicalKeyboardKey.home) {
      target = widget.min;
    } else if (key == LogicalKeyboardKey.end) {
      target = widget.max;
    } else {
      target = null;
    }
    if (target == null || !_report(target)) return KeyEventResult.ignored;
    return KeyEventResult.handled;
  }

  void _onDragStart(DragStartDetails details) => setState(() {
    _dragging = true;
    _dragStart = _current;
    _dragOffset = 0;
  });

  void _onDragUpdate(DragUpdateDetails details) {
    _dragOffset += details.delta.dx;
    _report(_dragStart + _growthFor(_dragOffset));
  }

  void _onDragEnd() => setState(() => _dragging = false);

  /// [size] in the announced unit, as a whole number.
  String _format(double size) {
    final percentOf = widget.percentOf;
    final value = percentOf != null && percentOf > 0
        ? size / percentOf * 100
        : size;
    return '${value.round()}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final enabled = _enabled;
    const step = DsSize.resizeKeyboardStep;
    final value = _clamp(widget.value);
    final showRing =
        enabled &&
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final layer = !enabled
        ? null
        : _dragging
        ? DsState.pressed
        : _hovered
        ? DsState.hover
        : null;

    final target = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        color: layer == null ? null : colors.onSurface.withValues(alpha: layer),
        shape: DsShape.shapeFull.copyWith(
          side: showRing
              ? context.dsElevations.focusIndicator.copyWith(
                  color: colors.primary,
                )
              : BorderSide.none,
        ),
      ),
      child: SizedBox(
        width: DsSize.resizeHandle,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.outline,
              borderRadius: DsShape.radiusFull,
            ),
            child: const SizedBox(
              width: DsSize.resizeGripWidth,
              height: DsSize.resizeGripLength,
            ),
          ),
        ),
      ),
    );

    if (!enabled) return ExcludeSemantics(child: target);

    return Semantics(
      container: true,
      role: SemanticsRole.slider,
      slider: true,
      label: widget.semanticLabel,
      value: _format(value),
      minValue: _format(widget.min),
      maxValue: _format(widget.max),
      increasedValue: _format(_clamp(value + step)),
      decreasedValue: _format(_clamp(value - step)),
      onIncrease: value < widget.max ? () => _report(value + step) : null,
      onDecrease: value > widget.min ? () => _report(value - step) : null,
      child: Focus(
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: _onKey,
        child: MouseRegion(
          cursor: SystemMouseCursors.resizeColumn,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // The handle follows the pointer from the press, slop included.
            dragStartBehavior: DragStartBehavior.down,
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: (_) => _onDragEnd(),
            onHorizontalDragCancel: _onDragEnd,
            child: target,
          ),
        ),
      ),
    );
  }
}
