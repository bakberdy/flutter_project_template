import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The calendar's single tab stop. While it has the primary focus, grid
/// keys go to [onMove] (with Shift held or not) and Enter / Space to
/// [onActivate]; keys pressed on a nested button (month arrows) are left to
/// that button. [builder] learns whether to draw the focus ring: only with
/// the primary focus in keyboard highlight mode.
class DsCalendarFocus extends StatefulWidget {
  const DsCalendarFocus({
    required this.onMove,
    required this.onActivate,
    required this.builder,
    this.autofocus = false,
    super.key,
  });

  /// Returns false when the key is not a grid key.
  final bool Function(LogicalKeyboardKey key, {required bool shift}) onMove;
  final VoidCallback onActivate;
  final Widget Function(BuildContext context, bool showRing) builder;
  final bool autofocus;

  @override
  State<DsCalendarFocus> createState() => _DsCalendarFocusState();
}

class _DsCalendarFocusState extends State<DsCalendarFocus> {
  final FocusNode _node = FocusNode(debugLabel: 'DsCalendar');

  @override
  void initState() {
    super.initState();
    _node.addListener(_changed);
    FocusManager.instance.addHighlightModeListener(_highlightChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_highlightChanged);
    _node
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  void _highlightChanged(FocusHighlightMode _) => setState(() {});

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!node.hasPrimaryFocus || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      widget.onActivate();
      return KeyEventResult.handled;
    }
    final shift = HardwareKeyboard.instance.isShiftPressed;
    return widget.onMove(key, shift: shift)
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final showRing =
        _node.hasPrimaryFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Focus(
      focusNode: _node,
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      child: widget.builder(context, showRing),
    );
  }
}
