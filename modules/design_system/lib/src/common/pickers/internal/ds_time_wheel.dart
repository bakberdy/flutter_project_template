import 'package:design_system/src/common/feedback/ds_haptics.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_focus.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// One column of the `TimePicker` wheel (hours or minutes): two values
/// before, the chosen value (`headline/small` `On Secondary Container`)
/// and two values after (`title/large` `On Surface Variant`), each in a
/// 96 × 44 row. The band behind the chosen value belongs to the picker.
///
/// It is one adjustable control named [label]: semantics increase /
/// decrease, Arrow Up / Arrow Down, a vertical drag (one step per neighbour
/// row), the mouse wheel and a tap on a neighbour move it by one of
/// [values], wrapping at the ends. Every "down" input (Arrow Down, a
/// drag down, the wheel scrolled down, a tap on the value above) goes to
/// the previous value; every "up" input to the next. The keyboard focus
/// ring (2 dp `Primary`, Corner/Medium) surrounds the chosen value.
class DsTimeWheel extends StatefulWidget {
  const DsTimeWheel({
    required this.label,
    required this.values,
    required this.index,
    required this.onChanged,
    this.autofocus = false,
    super.key,
  }) : assert(values.length > 0, 'A wheel needs values');

  final String label;
  final List<int> values;
  final int index;
  final ValueChanged<int> onChanged;
  final bool autofocus;

  /// Two digits, as the wheel and the quick times show them.
  static String format(int value) => value.toString().padLeft(2, '0');

  @override
  State<DsTimeWheel> createState() => _DsTimeWheelState();
}

class _DsTimeWheelState extends State<DsTimeWheel> {
  final FocusNode _node = FocusNode(debugLabel: 'DsTimeWheel');
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _node.addListener(_rebuild);
    FocusManager.instance.addHighlightModeListener(_highlightChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_highlightChanged);
    _node
      ..removeListener(_rebuild)
      ..dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  void _highlightChanged(FocusHighlightMode _) => setState(() {});

  int _wrapped(int delta) => (widget.index + delta) % widget.values.length;

  void _step(int delta) {
    DsHaptics.selection();
    widget.onChanged(_wrapped(delta));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => 1,
      LogicalKeyboardKey.arrowDown => -1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;
    _step(delta);
    return KeyEventResult.handled;
  }

  void _onDrag(DragUpdateDetails details, double rowExtent) {
    _drag += details.primaryDelta ?? 0;
    // Dragging up brings the next value into the band.
    while (_drag <= -rowExtent) {
      _drag += rowExtent;
      _step(1);
    }
    while (_drag >= rowExtent) {
      _drag -= rowExtent;
      _step(-1);
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || event.scrollDelta.dy == 0) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      // Down (a positive delta) goes to the previous value, like Arrow
      // Down and a drag down.
      (resolved) => _step(
        (resolved as PointerScrollEvent).scrollDelta.dy > 0 ? -1 : 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final values = widget.values;
    String at(int delta) => DsTimeWheel.format(values[_wrapped(delta)]);
    final ring =
        _node.hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    // One row: the drag distance of one step.
    final rowExtent = DsTimeWheelRow.extent(context);

    return Semantics(
      label: widget.label,
      value: at(0),
      increasedValue: at(1),
      decreasedValue: at(-1),
      onIncrease: () => _step(1),
      onDecrease: () => _step(-1),
      excludeSemantics: true,
      child: Focus(
        focusNode: _node,
        autofocus: widget.autofocus,
        onKeyEvent: _onKey,
        child: Listener(
          onPointerSignal: _onPointerSignal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _node.requestFocus,
            onVerticalDragStart: (_) => _drag = 0,
            onVerticalDragUpdate: (details) => _onDrag(details, rowExtent),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final delta in const [-2, -1])
                  _NeighbourRow(text: at(delta), onTap: () => _step(delta)),
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: ShapeDecoration(
                    shape: RoundedRectangleBorder(
                      borderRadius: DsShape.radiusMedium,
                      side: ring
                          ? BorderSide(
                              color: scheme.primary,
                              width: DsFocus.width,
                            )
                          : BorderSide.none,
                    ),
                  ),
                  child: DsTimeWheelRow(
                    child: Text(
                      at(0),
                      style: text.headlineSmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
                for (final delta in const [1, 2])
                  _NeighbourRow(text: at(delta), onTap: () => _step(delta)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A value above or below the selected one; a tap moves the wheel to it.
class _NeighbourRow extends StatelessWidget {
  const _NeighbourRow({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: DsTimeWheelRow(
      child: Text(
        text,
        style: context.dsText.titleLarge?.copyWith(
          color: context.dsColors.onSurfaceVariant,
        ),
      ),
    ),
  );
}

/// One row of the wheel (`.Internal/TimeSegment`): at least 96 × 44 with
/// the value centred; it grows with the text scale.
class DsTimeWheelRow extends StatelessWidget {
  const DsTimeWheelRow({required this.child, super.key});

  /// The height of a row at the current text scale.
  static double extent(BuildContext context) {
    final style = context.dsText.headlineSmall;
    final line =
        MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 0) *
        (style?.height ?? 1);
    return line > DsSize.timeWheelRowHeight ? line : DsSize.timeWheelRowHeight;
  }

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: DsSize.timeWheelRowWidth,
    height: extent(context),
    child: Center(child: child),
  );
}
