import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the paint of a desktop part from its interaction states.
typedef DsInteractionBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// Pointer and keyboard handling of desktop parts that draw their Figma
/// interaction states themselves: the fill swaps of
/// `.Desktop/Internal/TableRow` and `.Desktop/Internal/PageNumber`, and the
/// idle `Desktop/FileUpload` card (state layer and focus ring over the
/// whole card, which is one button).
///
/// Reports `hovered`, `pressed`, `focused` (only while focus came from the
/// keyboard, as the focus ring) and `disabled` to [builder]. A tap,
/// Enter or Space calls [onTap]; [onKeyEvent] sees every key first and can
/// claim it. Without [onTap] and [onKeyEvent] the part takes no focus.
class DsInteractionFrame extends StatefulWidget {
  const DsInteractionFrame({
    required this.builder,
    this.onTap,
    this.onKeyEvent,
    this.focusNode,
    this.enabled = true,
    super.key,
  });

  final DsInteractionBuilder builder;
  final VoidCallback? onTap;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;
  final FocusNode? focusNode;
  final bool enabled;

  @override
  State<DsInteractionFrame> createState() => _DsInteractionFrameState();
}

class _DsInteractionFrameState extends State<DsInteractionFrame> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _interactive =>
      widget.enabled && (widget.onTap != null || widget.onKeyEvent != null);

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void didUpdateWidget(DsInteractionFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_interactive) {
      _hovered = false;
      _pressed = false;
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused) setState(() {});
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_interactive) return KeyEventResult.ignored;
    final custom = widget.onKeyEvent?.call(event) ?? KeyEventResult.ignored;
    if (custom != KeyEventResult.ignored) return custom;
    final onTap = widget.onTap;
    if (onTap == null || event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      onTap();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final interactive = _interactive;
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (interactive && _hovered) WidgetState.hovered,
      if (interactive && _pressed) WidgetState.pressed,
      if (interactive &&
          _focused &&
          FocusManager.instance.highlightMode == FocusHighlightMode.traditional)
        WidgetState.focused,
    };
    final onTap = interactive ? widget.onTap : null;

    return Focus(
      focusNode: widget.focusNode,
      canRequestFocus: interactive,
      skipTraversal: !interactive,
      onFocusChange: (focused) => setState(() => _focused = focused),
      onKeyEvent: _onKey,
      child: MouseRegion(
        cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) {
          if (interactive) setState(() => _hovered = true);
        },
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: onTap == null ? null : (_) => _setPressed(true),
          onTapUp: onTap == null ? null : (_) => _setPressed(false),
          onTapCancel: onTap == null ? null : () => _setPressed(false),
          onTap: onTap,
          child: widget.builder(context, states),
        ),
      ),
    );
  }
}
