import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/ds_text_field.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma frame `Control` of the text-entry components: background and
/// stroke, `Hover Layer`, the auto-layout content in [child] and the
/// `Focus Indicator`.
///
/// The hover layer and the focus indicator are painted around the content
/// and never change its layout; the control grows from [minHeight] with its
/// content. A tap on the padding focuses [focusNode]. The whole control is
/// one tap region with the text input, so tapping its buttons keeps the
/// keyboard open.
class DsFieldControl extends StatefulWidget {
  const DsFieldControl({
    required this.appearance,
    required this.availability,
    required this.error,
    required this.focusNode,
    required this.minHeight,
    required this.padding,
    required this.child,
    this.disabledOutline = true,
    this.multiline = false,
    super.key,
  });

  final DsTextFieldAppearance appearance;
  final DsFieldAvailability availability;
  final bool error;
  final FocusNode focusNode;
  final double minHeight;
  final EdgeInsets padding;

  /// Whether the disabled variant draws the 12 % outline (absent from
  /// `Shared/TextField/Filled/Compact`).
  final bool disabledOutline;

  /// Whether the control holds several lines (`TextArea`): its corners use
  /// the radius of the rounded ends of a single-line field instead of
  /// Corner/Full.
  final bool multiline;

  final Widget child;

  @override
  State<DsFieldControl> createState() => _DsFieldControlState();
}

class _DsFieldControlState extends State<DsFieldControl> {
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(DsFieldControl oldWidget) {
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

  void _onFocus() => setState(() {});

  void _setHovered(bool hovered) {
    if (_hovered != hovered) setState(() => _hovered = hovered);
  }

  @override
  Widget build(BuildContext context) {
    final style = DsFieldStyle.of(
      context.dsColors,
      context.dsText,
      appearance: widget.appearance,
      availability: widget.availability,
      error: widget.error,
      focused: widget.focusNode.hasFocus,
      disabledOutline: widget.disabledOutline,
      multiline: widget.multiline,
    );
    final hover = _hovered ? style.hover : null;
    final focusRing = style.focusRing;

    return TextFieldTapRegion(
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // The input inside already exposes tap and focus; this tap on the
          // padding would be an unlabeled duplicate for screen readers.
          excludeFromSemantics: true,
          onTap: widget.availability.isDisabled
              ? null
              : widget.focusNode.requestFocus,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: style.fill,
              shape: RoundedRectangleBorder(
                borderRadius: style.radius,
                side: style.border,
              ),
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: hover,
                shape: RoundedRectangleBorder(borderRadius: style.radius),
              ),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: focusRing == null
                    ? const BoxDecoration()
                    : ShapeDecoration(
                        shape: RoundedRectangleBorder(
                          borderRadius: style.radius,
                          side: context.dsElevations.focusIndicator.copyWith(
                            color: focusRing,
                          ),
                        ),
                      ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: widget.minHeight),
                  child: Padding(
                    padding: widget.padding,
                    child: IconTheme.merge(
                      data: IconThemeData(color: style.icon),
                      child: widget.child,
                    ),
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

/// The gap between the items of `Control`.
const double dsFieldControlGap = DsSpacing.spacing8;
