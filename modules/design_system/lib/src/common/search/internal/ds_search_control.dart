import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma frame `Search control` of `Shared/SearchBar`: the
/// `Surface Container` pill (Corner/Full, at least 48 high), the
/// `Hover Layer` and the 2 dp `Primary` focus indicator, around the
/// auto-layout content in [child].
///
/// The focus indicator shows only when the bar got the focus by keyboard or
/// mouse; after a touch the cursor and the on-screen keyboard show it.
///
/// The hover layer and the focus indicator are painted around the content
/// and never change its layout. A tap on the padding focuses [focusNode];
/// the whole control is one tap region with the text input, so tapping the
/// clear button keeps the keyboard open.
class DsSearchControl extends StatefulWidget {
  const DsSearchControl({
    required this.focusNode,
    required this.enabled,
    required this.padding,
    required this.child,
    super.key,
  });

  final FocusNode focusNode;

  /// Figma `Availability=Enabled`; false ignores hover, taps and focus.
  final bool enabled;

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  State<DsSearchControl> createState() => _DsSearchControlState();
}

class _DsSearchControlState extends State<DsSearchControl> {
  bool _hovered = false;

  /// The focus came by keyboard or mouse: decided when the bar gets it, so
  /// typing after a tap does not bring the indicator up.
  bool _ring = false;
  bool _hadFocus = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(DsSearchControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() => setState(() {
    final focused = widget.focusNode.hasFocus;
    if (focused && _hadFocus) return;
    _hadFocus = focused;
    _ring =
        focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
  });

  void _setHovered(bool hovered) {
    if (_hovered != hovered) setState(() => _hovered = hovered);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final enabled = widget.enabled;
    final ring = enabled && _ring;

    return TextFieldTapRegion(
      child: MouseRegion(
        // The padding behaves like the text input it surrounds.
        cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Only widens the target: the text field is the one node.
          excludeFromSemantics: true,
          onTap: enabled ? widget.focusNode.requestFocus : null,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.surfaceContainer,
              shape: const RoundedRectangleBorder(
                borderRadius: DsShape.radiusFull,
              ),
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: enabled && _hovered
                    ? colors.onSurface.withValues(alpha: DsState.hover)
                    : null,
                shape: const RoundedRectangleBorder(
                  borderRadius: DsShape.radiusFull,
                ),
              ),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: ring
                    ? ShapeDecoration(
                        shape: RoundedRectangleBorder(
                          borderRadius: DsShape.radiusFull,
                          side: context.dsElevations.focusIndicator.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      )
                    : const BoxDecoration(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: DsSize.textFieldMedium,
                  ),
                  child: Padding(padding: widget.padding, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
