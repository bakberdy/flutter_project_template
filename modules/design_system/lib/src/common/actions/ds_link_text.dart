import 'package:design_system/src/common/actions/ds_link.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// One run of a [DsLinkText] paragraph.
sealed class DsTextPart {
  const DsTextPart();
}

/// A run of body text in `On Surface`.
final class DsPlainPart extends DsTextPart {
  const DsPlainPart(this.text);

  final String text;
}

/// A `Shared/Link` inside the paragraph: [label] names the destination,
/// never "click here"; [onPressed] null is `Availability=Disabled`.
final class DsLinkPart extends DsTextPart {
  const DsLinkPart({required this.label, required this.onPressed})
    : assert(label != '', 'A link needs a label');

  final String label;
  final VoidCallback? onPressed;
}

/// `Shared/Link` inside a paragraph (Figma `Layout & Resizing`: "inside a
/// paragraph — an inline span; wraps by words").
///
/// The text flows as one paragraph and every link wraps with it. A link is
/// `Primary`, underlined while hovered or pressed, has the semantics of a
/// link and takes keyboard focus in reading order: the `Focus Ring` (2 dp,
/// `Corner/Extra-small`) is drawn around each line box of the focused link
/// and Enter opens it. A link in running text keeps the line height as its
/// target (Figma Global Rules D8: the WCAG 2.5.8 inline exception).
class DsLinkText extends StatefulWidget {
  const DsLinkText({
    required this.parts,
    this.size = DsLinkSize.medium,
    this.textAlign = TextAlign.start,
    super.key,
  });

  final List<DsTextPart> parts;

  /// The body style of the paragraph: `body/medium` or `body/large`.
  final DsLinkSize size;

  final TextAlign textAlign;

  @override
  State<DsLinkText> createState() => _DsLinkTextState();
}

class _DsLinkTextState extends State<DsLinkText> {
  final _textKey = GlobalKey();
  final _links = <_InlineLink>[];
  int? _hovered;
  int? _pressed;
  int? _focused;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
    _syncLinks();
  }

  @override
  void didUpdateWidget(DsLinkText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncLinks();
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    for (final link in _links) {
      link.dispose();
    }
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused != null) setState(() {});
  }

  /// Keeps one focus node and one recognizer per link, in reading order.
  void _syncLinks() {
    final parts = widget.parts.whereType<DsLinkPart>().toList();
    while (_links.length > parts.length) {
      _links.removeLast().dispose();
    }
    for (var i = 0; i < parts.length; i++) {
      if (i == _links.length) _links.add(_InlineLink(_onFocusChange));
      final index = i;
      final onPressed = parts[i].onPressed;
      final link = _links[i]..onPressed = onPressed;
      link.recognizer
        ..onTap = onPressed
        ..onTapDown = (onPressed == null
            ? null
            : (_) => setState(() => _pressed = index))
        ..onTapUp = ((_) => _release(index))
        ..onTapCancel = (() => _release(index));
      link.focusNode.canRequestFocus = onPressed != null;
    }
  }

  // Mouse exits can arrive after dispose (the pointer leaves a removed
  // paragraph), so hover changes check that the state is still mounted.
  void _hover(int index) {
    if (mounted) setState(() => _hovered = index);
  }

  void _unhover(int index) {
    if (mounted && _hovered == index) setState(() => _hovered = null);
  }

  void _release(int index) {
    if (_pressed == index) setState(() => _pressed = null);
  }

  void _onFocusChange() {
    final focused = _links.indexWhere((link) => link.focusNode.hasFocus);
    final next = focused < 0 ? null : focused;
    if (next != _focused) setState(() => _focused = next);
  }

  bool get _showRing =>
      _focused != null &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final body = switch (widget.size) {
      DsLinkSize.medium => context.dsText.bodyMedium,
      DsLinkSize.large => context.dsText.bodyLarge,
    };
    final disabled = scheme.onSurface.withValues(
      alpha: DsState.disabledContent,
    );
    final spans = <InlineSpan>[];
    final ranges = <TextRange>[];
    var offset = 0;
    var linkIndex = 0;
    for (final part in widget.parts) {
      switch (part) {
        case DsPlainPart(:final text):
          spans.add(TextSpan(text: text));
          offset += text.length;
        case DsLinkPart(:final label, :final onPressed):
          final index = linkIndex++;
          final enabled = onPressed != null;
          final underline = enabled && (_hovered == index || _pressed == index);
          final color = enabled ? scheme.primary : disabled;
          spans.add(
            TextSpan(
              text: label,
              recognizer: enabled ? _links[index].recognizer : null,
              mouseCursor: enabled
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              onEnter: enabled ? (_) => _hover(index) : null,
              onExit: enabled ? (_) => _unhover(index) : null,
              style: TextStyle(
                color: color,
                decoration: underline
                    ? TextDecoration.underline
                    : TextDecoration.none,
                decorationColor: color,
              ),
            ),
          );
          ranges.add(TextRange(start: offset, end: offset + label.length));
          offset += label.length;
      }
    }

    Widget text = CustomPaint(
      foregroundPainter: _FocusRingPainter(
        paragraph: () =>
            _textKey.currentContext?.findRenderObject() as RenderParagraph?,
        range: switch (_focused) {
          final int focused when _showRing => ranges[focused],
          _ => null,
        },
        side: context.dsElevations.focusIndicator.copyWith(
          color: scheme.primary,
        ),
      ),
      child: Text.rich(
        TextSpan(
          style: body?.copyWith(color: scheme.onSurface),
          children: spans,
        ),
        key: _textKey,
        textAlign: widget.textAlign,
      ),
    );
    // Wrapped from the last link inwards, so the first link is the
    // outermost focus node and traversal follows reading order.
    for (var i = _links.length - 1; i >= 0; i--) {
      final link = _links[i];
      text = FocusTraversalOrder(
        order: NumericFocusOrder(i.toDouble()),
        child: Focus(
          focusNode: link.focusNode,
          includeSemantics: false,
          onKeyEvent: (node, event) => _onKey(link, event),
          child: text,
        ),
      );
    }
    return FocusTraversalGroup(policy: OrderedTraversalPolicy(), child: text);
  }

  KeyEventResult _onKey(_InlineLink link, KeyEvent event) {
    final onPressed = link.onPressed;
    if (onPressed == null || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      onPressed();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
}

/// The focus node and the tap recognizer of one inline link.
class _InlineLink {
  _InlineLink(VoidCallback onFocusChange)
    : focusNode = FocusNode(debugLabel: 'DsLinkText link') {
    focusNode.addListener(onFocusChange);
  }

  final FocusNode focusNode;
  final TapGestureRecognizer recognizer = TapGestureRecognizer();
  VoidCallback? onPressed;

  void dispose() {
    focusNode.dispose();
    recognizer.dispose();
  }
}

/// Draws the `Focus Ring` around every line box of the focused link.
class _FocusRingPainter extends CustomPainter {
  _FocusRingPainter({
    required this.paragraph,
    required this.range,
    required this.side,
  });

  final RenderParagraph? Function() paragraph;
  final TextRange? range;
  final BorderSide side;

  @override
  void paint(Canvas canvas, Size size) {
    final range = this.range;
    final render = paragraph();
    if (range == null || render == null || !render.hasSize) return;
    final boxes = render.getBoxesForSelection(
      TextSelection(baseOffset: range.start, extentOffset: range.end),
    );
    for (final box in boxes) {
      final rect = box.toRect();
      DsShape.shapeExtraSmall
          .copyWith(side: side)
          .paint(canvas, rect, textDirection: box.direction);
    }
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.range != range || oldDelegate.side != side;
}
