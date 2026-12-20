import 'package:design_system/src/common/containers/ds_container.dart';
import 'package:design_system/src/common/containers/internal/ds_container_content.dart';
import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/containers/internal/ds_surface.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Size` of `Shared/Card`.
enum DsCardSize {
  /// Full-width vertical feeds; at least 240 wide where the parent allows.
  regular,

  /// Horizontal carousels and grids of two or more columns; no minimum
  /// width.
  compact,
}

/// `Shared/Card`: a `Shared/Container` that is one tap target.
///
/// The whole card is the only target, so it carries no action of its own.
/// Hovered swaps the fill to `Surface Container High`, pressed to `Surface
/// Container Highest`; keyboard focus draws the 2 dp `Primary` ring inside;
/// Where the width is unbounded (a horizontal list) it is 240 wide.
/// [onTap] null is `Availability=Disabled` (the card at 0.38 opacity, not
/// focusable). Screen readers read the card as one button made of
/// [semanticLabel] (when given) and its texts.
///
/// [title] and [body] are the container's; product cards compose their
/// own content in [body].
class DsCard extends StatefulWidget {
  const DsCard({
    required this.onTap,
    this.appearance = DsContainerAppearance.filled,
    this.size = DsCardSize.regular,
    this.title,
    this.body,
    this.semanticLabel,
    super.key,
  }) : assert(title != null || body != null, 'A card needs a title or a body');

  final VoidCallback? onTap;
  final DsContainerAppearance appearance;
  final DsCardSize size;

  /// Figma `Title`, `title/medium`.
  final String? title;

  /// Figma `Body` slot, drawn in `body/medium`.
  final Widget? body;

  /// Accessible name added before the texts of the card.
  final String? semanticLabel;

  @override
  State<DsCard> createState() => _DsCardState();
}

class _DsCardState extends State<DsCard> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  @override
  void didUpdateWidget(DsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _hovered = false;
      _pressed = false;
    }
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused) setState(() {});
  }

  bool get _showFocusRing =>
      _enabled &&
      _focused &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    // Filled keeps its Surface Container Highest fill under an On Surface
    // state layer; Outlined and Elevated step the fill up instead.
    final filled = widget.appearance == DsContainerAppearance.filled;
    final background = !_enabled || !(_pressed || _hovered)
        ? null
        : filled
        ? Color.alphaBlend(
            scheme.onSurface.withValues(
              alpha: _pressed ? DsState.pressed : DsState.hover,
            ),
            scheme.surfaceContainerHighest,
          )
        : _pressed
        ? scheme.surfaceContainerHighest
        : scheme.surfaceContainerHigh;
    // No ink: the variants change the fill instead of drawing a layer.
    final noInk = WidgetStatePropertyAll<Color?>(
      scheme.surface.withValues(alpha: 0),
    );

    final card = MergeSemantics(
      child: Semantics(
        button: true,
        enabled: _enabled,
        label: widget.semanticLabel,
        child: DsSurface(
          appearance: widget.appearance,
          background: background,
          focusRing: _showFocusRing,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onTap,
              canRequestFocus: _enabled,
              onHover: (value) => setState(() => _hovered = value),
              onHighlightChanged: (value) => setState(() => _pressed = value),
              onFocusChange: (value) => setState(() => _focused = value),
              splashFactory: NoSplash.splashFactory,
              overlayColor: noInk,
              child: DsContainerContent(
                title: widget.title,
                body: widget.body,
                titleIsHeader: false,
              ),
            ),
          ),
        ),
      ),
    );

    return DsFiniteWidth(
      fallback: DsSize.containerMinWidth,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.size == DsCardSize.regular
              ? DsSize.containerMinWidth
              : 0,
        ),
        child: _enabled
            ? card
            : Opacity(opacity: DsState.disabledContent, child: card),
      ),
    );
  }
}
