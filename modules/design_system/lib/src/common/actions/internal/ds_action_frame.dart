import 'dart:ui' show SemanticsRole;

import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/internal/ds_action_states.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/common/actions/internal/ds_touch_target.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// The layers every action shares: `Background` and stroke, `State
/// Layer`, `Focus Ring` and `Touch Target`, around the auto-layout content
/// in [child].
///
/// The background, the state layer and the focus ring are painted around
/// the content and never change its layout. The ring shows only while the
/// action has keyboard focus. [busy] keeps the action enabled in semantics
/// but ignores taps, and announces the design-system "loading" value.
class DsActionFrame extends StatefulWidget {
  const DsActionFrame({
    required this.style,
    required this.shape,
    required this.enabled,
    required this.onTap,
    required this.child,
    this.minSize = Size.zero,
    this.padding = EdgeInsets.zero,
    this.busy = false,
    this.semanticLabel,
    this.semanticHint,
    this.isLink = false,
    this.toggled,
    this.expanded,
    this.selected,
    this.inMutuallyExclusiveGroup = false,
    this.focusNode,
    this.touchTarget,
    this.touchTargetAlignment = AlignmentDirectional.center,
    this.touchTargetWidensHitTest = true,
    this.clipContent = true,
    this.statesController,
    this.role = SemanticsRole.none,
    this.delegateStates = false,
    super.key,
  });

  final DsActionStyle style;
  final OutlinedBorder shape;

  /// Figma `Availability`: false draws nothing interactive.
  final bool enabled;

  final VoidCallback? onTap;

  /// Figma min width and min height of the auto-layout frame.
  final Size minSize;

  /// Figma auto-layout padding.
  final EdgeInsetsGeometry padding;

  /// Figma `Loading` / `Async=Loading`.
  final bool busy;

  /// Accessible name when the content has no text, for example an icon.
  /// The tap and focus semantics of the action stay exposed.
  final String? semanticLabel;

  /// What activating the action does, when the label does not say it.
  final String? semanticHint;

  final bool isLink;
  final bool? toggled;
  final bool? expanded;

  /// Selected state of a chip or a segment, announced by screen readers.
  final bool? selected;

  /// Whether the action is one choice of a group that keeps one selection.
  final bool inMutuallyExclusiveGroup;

  /// Lets a group move keyboard focus between its actions.
  final FocusNode? focusNode;

  /// Minimum hit area around the action; null takes the platform minimum
  /// (see [DsTouchTarget]), [Size.zero] when a parent provides it
  /// instead.
  final Size? touchTarget;

  /// See [DsTouchTarget.alignment].
  final AlignmentGeometry touchTargetAlignment;

  /// See [DsTouchTarget.widensHitTest].
  final bool touchTargetWidensHitTest;

  /// Whether [child] is clipped to [shape]. False keeps the semantics
  /// bounds of a nested action (the remove glyph of an input chip) from
  /// being cut to the frame; the state layer still follows [shape].
  final bool clipContent;

  /// Lets a component restyle itself from the runtime interaction states.
  final WidgetStatesController? statesController;

  /// Semantics role of the action; a role other than none (for example a
  /// tab) replaces the button flag.
  final SemanticsRole role;

  /// Whether the content paints the state layer and the focus ring itself
  /// (read with [DsActionStates.maybeOf]) instead of the frame painting
  /// them over its whole shape. The whole frame still takes taps and focus.
  final bool delegateStates;

  final Widget child;

  @override
  State<DsActionFrame> createState() => _DsActionFrameState();
}

class _DsActionFrameState extends State<DsActionFrame> {
  bool _focused = false;
  WidgetStatesController? _ownStates;

  /// Listened to only while [DsActionFrame.delegateStates] is on.
  WidgetStatesController? _listened;

  WidgetStatesController? get _states => widget.delegateStates
      ? widget.statesController ?? (_ownStates ??= WidgetStatesController())
      : widget.statesController;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
    _listen();
  }

  @override
  void didUpdateWidget(DsActionFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    _listen();
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    _listened?.removeListener(_onStates);
    _ownStates?.dispose();
    super.dispose();
  }

  void _listen() {
    final next = widget.delegateStates ? _states : null;
    if (identical(next, _listened)) return;
    _listened?.removeListener(_onStates);
    _listened = next?..addListener(_onStates);
  }

  void _onStates() {
    if (!mounted) return;
    // The InkWell updates its states while it builds (for example
    // `disabled`); rebuild after that frame instead of during it.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
      return;
    }
    setState(() {});
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused) setState(() {});
  }

  void _onFocusChange(bool focused) => setState(() => _focused = focused);

  void _onTap() {
    if (!widget.busy) widget.onTap?.call();
  }

  bool get _showFocusRing =>
      _focused &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final interactive = widget.enabled && !widget.busy;
    final loading = widget.busy
        ? Localizations.of<DesignSystemLocalizations>(
            context,
            DesignSystemLocalizations,
          )?.actionLoading
        : null;
    final label = widget.semanticLabel;
    final delegate = widget.delegateStates;
    final ring = context.dsElevations.focusIndicator.copyWith(
      color: style.focusRing,
    );
    final states = _states;
    var content = widget.child;
    if (delegate) {
      content = DsActionStates(
        stateLayer:
            _StateLayer(
              style.stateLayer,
            ).resolve(
              interactive
                  ? states?.value ?? const {}
                  : const {
                      WidgetState.disabled,
                    },
            ),
        focusRing: _showFocusRing && widget.enabled ? ring : null,
        child: content,
      );
    }

    return DsTouchTarget(
      minSize: widget.touchTarget,
      alignment: widget.touchTargetAlignment,
      widensHitTest: widget.touchTargetWidensHitTest,
      child: Semantics(
        button: !widget.isLink && widget.role == SemanticsRole.none,
        role: widget.role,
        link: widget.isLink,
        enabled: widget.enabled,
        toggled: widget.toggled,
        expanded: widget.expanded,
        selected: widget.selected,
        inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup,
        label: label,
        hint: widget.semanticHint,
        value: loading,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: style.background,
            shape: widget.shape.copyWith(side: style.border ?? BorderSide.none),
            shadows: style.shadows,
          ),
          child: DecoratedBox(
            decoration: _showFocusRing && !delegate
                ? ShapeDecoration(shape: widget.shape.copyWith(side: ring))
                : const BoxDecoration(),
            position: DecorationPosition.foreground,
            child: Material(
              type: MaterialType.transparency,
              shape: widget.shape,
              clipBehavior: widget.clipContent ? Clip.antiAlias : Clip.none,
              child: InkWell(
                // While busy the action keeps its tap handler (so it keeps
                // keyboard focus) but ignores taps.
                onTap: widget.enabled && widget.onTap != null ? _onTap : null,
                mouseCursor: widget.busy ? SystemMouseCursors.basic : null,
                focusNode: widget.focusNode,
                onFocusChange: _onFocusChange,
                canRequestFocus: widget.enabled,
                statesController: states,
                customBorder: widget.shape,
                splashFactory: NoSplash.splashFactory,
                overlayColor: delegate || !interactive
                    ? WidgetStatePropertyAll(
                        style.stateLayer.withValues(alpha: 0),
                      )
                    : _StateLayer(style.stateLayer),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widget.minSize.width,
                    minHeight: widget.minSize.height,
                  ),
                  child: Padding(
                    padding: widget.padding,
                    child: IconTheme.merge(
                      data: IconThemeData(color: style.content),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: style.content),
                        child: content,
                      ),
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

/// Figma `State Layer`: [color] at the `DsState` opacity of the
/// interaction.
class _StateLayer extends WidgetStateProperty<Color?> {
  _StateLayer(this.color);

  final Color color;

  @override
  Color? resolve(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return null;
    if (states.contains(WidgetState.pressed)) {
      return color.withValues(alpha: DsState.pressed);
    }
    if (states.contains(WidgetState.focused)) {
      return color.withValues(alpha: DsState.focus);
    }
    if (states.contains(WidgetState.hovered)) {
      return color.withValues(alpha: DsState.hover);
    }
    return null;
  }
}
