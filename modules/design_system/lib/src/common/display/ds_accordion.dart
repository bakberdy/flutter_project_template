import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Accordion`: a disclosure without an outline — the title with a
/// 20 dp arrow, and [content] shown below it while [expanded].
///
/// The surface is `Surface` with Corner/Medium, padding 16 and gap 8;
/// hover, focus and press turn it `Surface Container Low`, and keyboard
/// focus adds the 2 dp `Primary` ring. The whole header (at least 48 dp
/// high) is the button: a tap, Enter or Space reports the new state to
/// [onExpansionChanged], and screen readers hear it as a button with its
/// expanded or collapsed state. [content] opens with a short size
/// animation (none under reduced motion); while collapsed it stays mounted
/// (keeping its state) but is offstage and out of focus and semantics, and
/// focus inside it moves to the header when it collapses. A null
/// [onExpansionChanged] is `Availability=Disabled`: drawn at 0.38 and
/// ignoring input.
class DsAccordion extends StatefulWidget {
  const DsAccordion({
    required this.title,
    required this.content,
    this.expanded = false,
    this.onExpansionChanged,
    super.key,
  });

  /// Figma `Title`; wraps onto as many lines as it needs.
  final String title;

  /// Figma `Content`, shown in `body/medium` `On Surface` unless it sets
  /// its own style.
  final Widget content;

  /// Figma `Expansion`.
  final bool expanded;

  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<DsAccordion> createState() => _DsAccordionState();
}

class _DsAccordionState extends State<DsAccordion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expansion = AnimationController(
    vsync: this,
    duration: DsMotion.durationMedium,
    value: widget.expanded ? 1 : 0,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _expansion,
    curve: DsMotion.easingStandard,
  );
  final FocusNode _headerFocus = FocusNode(debugLabel: 'DsAccordion');
  final FocusNode _contentFocus = FocusNode(
    debugLabel: 'DsAccordion content',
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _focused = false;
  bool _hovered = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void didUpdateWidget(DsAccordion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded == widget.expanded) return;
    // Focus inside content that is closing moves to the header.
    if (!widget.expanded && _contentFocus.hasFocus) {
      _headerFocus.requestFocus();
    }
    final target = widget.expanded ? 1.0 : 0.0;
    if (MediaQuery.disableAnimationsOf(context)) {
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
    _headerFocus.dispose();
    _contentFocus.dispose();
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused) setState(() {});
  }

  void _onFocusChange(bool focused) => setState(() => _focused = focused);

  void _onHover(bool hovered) => setState(() => _hovered = hovered);

  void _onHighlight(bool pressed) => setState(() => _pressed = pressed);

  void _toggle() => widget.onExpansionChanged?.call(!widget.expanded);

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final enabled = widget.onExpansionChanged != null;
    final showRing =
        enabled &&
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    final header = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      expanded: widget.expanded,
      child: InkWell(
        onTap: enabled ? _toggle : null,
        focusNode: _headerFocus,
        canRequestFocus: enabled,
        onFocusChange: _onFocusChange,
        onHover: _onHover,
        onHighlightChanged: _onHighlight,
        customBorder: DsShape.shapeMedium,
        splashFactory: NoSplash.splashFactory,
        // The background of the whole surface shows the interaction.
        overlayColor: WidgetStatePropertyAll(
          scheme.surface.withValues(alpha: 0),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: DsSize.touchTargetMobile,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              DsSpacing.spacing16,
              DsSpacing.spacing16,
              DsSpacing.spacing16,
              DsSpacing.spacing8,
            ),
            child: _Trigger(title: widget.title, turns: _curve),
          ),
        ),
      ),
    );

    // The content stays mounted (and keeps its state) while collapsed;
    // it is offstage and out of focus and semantics then.
    final collapsed = !widget.expanded;
    final content = ExcludeFocus(
      excluding: collapsed,
      child: ExcludeSemantics(
        excluding: collapsed,
        child: AnimatedBuilder(
          animation: _curve,
          builder: (context, child) => Offstage(
            offstage: _expansion.value == 0,
            child: ClipRect(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: _curve.value,
                child: child,
              ),
            ),
          ),
          child: Focus(
            focusNode: _contentFocus,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                DsSpacing.spacing16,
                DsSpacing.spacing0,
                DsSpacing.spacing16,
                DsSpacing.spacing8,
              ),
              child: DefaultTextStyle.merge(
                style: context.dsText.bodyMedium?.copyWith(
                  color: scheme.onSurface,
                ),
                child: widget.content,
              ),
            ),
          ),
        ),
      ),
    );

    final active = enabled && (_hovered || _focused || _pressed);
    Widget body = DecoratedBox(
      decoration: ShapeDecoration(
        shape: DsShape.shapeMedium,
        color: active ? scheme.surfaceContainerLow : scheme.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          content,
          // With the 8 under the header (Figma gap) and under the content,
          // the bottom padding is 16 whether collapsed or expanded.
          const SizedBox(height: DsSpacing.spacing8),
        ],
      ),
    );

    body = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: showRing
          ? ShapeDecoration(
              shape: DsShape.shapeMedium.copyWith(
                side: context.dsElevations.focusIndicator.copyWith(
                  color: scheme.primary,
                ),
              ),
            )
          : const BoxDecoration(),
      child: body,
    );

    return enabled
        ? body
        : Opacity(opacity: DsState.disabledContent, child: body);
  }
}

/// `Disclosure trigger`: the title in `title/medium` `On Surface` and the
/// 20 dp arrow, gap 12. The arrow points down while collapsed and turns
/// to point up as the accordion expands.
class _Trigger extends StatelessWidget {
  const _Trigger({required this.title, required this.turns});

  final String title;

  /// Expansion progress from 0 (collapsed) to 1 (expanded).
  final Animation<double> turns;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return Row(
      spacing: DsSpacing.spacing12,
      children: [
        Expanded(
          child: Text(
            title,
            style: context.dsText.titleMedium?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ),
        // Figma rotates `Arrow Forward` by a quarter turn down (Collapsed)
        // or up (Expanded).
        RotationTransition(
          turns: turns.drive(Tween(begin: 0.25, end: -0.25)),
          child: DsIcon(
            DsIcons.arrowForward,
            size: DsSize.accordionArrow,
            color: scheme.onSurface,
          ),
        ),
      ],
    );
  }
}
