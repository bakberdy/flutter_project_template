import 'package:design_system/src/common/feedback/ds_haptics.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// The row shared by `Shared/Checkbox`, `Shared/Radio` and `Shared/Switch`:
/// `Target` (state layer, [indicator], focus ring) and the optional
/// `Label Block`.
///
/// With a [label] the row fills the width its parent gives, is at least 48
/// high, and its text wraps; the whole row is the tap target. Without one
/// the row is only the target ([targetSize]). Taps, Space and Enter call
/// [onActivate] while [availability] is enabled. Read-only keeps the
/// control focusable without hover or pressed layers; disabled ignores
/// input and draws the target and the text at the disabled opacity.
class DsSelectionControl extends StatefulWidget {
  const DsSelectionControl({
    required this.availability,
    required this.onActivate,
    required this.indicator,
    required this.ringShape,
    required this.ringColor,
    required this.targetSize,
    this.label,
    this.description,
    this.semanticLabel,
    this.checked,
    this.mixed,
    this.toggled,
    this.inMutuallyExclusiveGroup = false,
    this.focusNode,
    this.skipTraversal = false,
    this.shortcuts = const {},
    this.onDragEnd,
    this.onDragUpdate,
    super.key,
  });

  final DsFieldAvailability availability;

  /// Called on a tap, Space or Enter while enabled; null keeps the value.
  final VoidCallback? onActivate;

  /// Figma `Indicator` / `Track`, drawn centred in the target.
  final Widget indicator;

  /// Figma `Focus Border`: drawn 4 outside the indicator.
  final OutlinedBorder ringShape;
  final Color ringColor;

  /// Figma `Target`.
  final Size targetSize;

  /// Figma `Label`; null hides the `Label Block`.
  final String? label;

  /// Figma `Description`; null hides it without a gap.
  final String? description;

  /// Accessible name when there is no [label].
  final String? semanticLabel;

  final bool? checked;
  final bool? mixed;
  final bool? toggled;
  final bool inMutuallyExclusiveGroup;
  final FocusNode? focusNode;

  /// Leaves the control out of Tab traversal, for a group with one stop.
  final bool skipTraversal;

  /// Extra keys handled while the control has focus (enabled or
  /// read-only).
  final Map<ShortcutActivator, VoidCallback> shortcuts;

  /// A horizontal drag on the target ended, with the distance it moved
  /// toward the end side (negative toward the start), mirrored in RTL.
  final ValueChanged<double>? onDragEnd;

  /// The distance of the running drag toward the end side (as for
  /// [onDragEnd]) each time it changes; 0 when the drag ends or cancels.
  final ValueChanged<double>? onDragUpdate;

  @override
  State<DsSelectionControl> createState() => _DsSelectionControlState();
}

class _DsSelectionControlState extends State<DsSelectionControl> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focusHighlight = false;
  double _dragDistance = 0;

  bool get _enabled => widget.availability.isEnabled;

  void _activate() {
    final activate = widget.onActivate;
    if (!_enabled || activate == null) return;
    DsHaptics.selection();
    activate();
  }

  void _setPressed(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  double _towardEnd(double distance) =>
      Directionality.of(context) == TextDirection.ltr ? distance : -distance;

  void _onDragUpdate(DragUpdateDetails details) {
    _dragDistance += details.primaryDelta ?? 0;
    widget.onDragUpdate?.call(_towardEnd(_dragDistance));
  }

  void _cancelDrag() {
    _dragDistance = 0;
    _setPressed(false);
    widget.onDragUpdate?.call(0);
  }

  void _onDragEnd(DragEndDetails details) {
    final distance = _dragDistance;
    _cancelDrag();
    if (!_enabled) return;
    widget.onDragEnd?.call(_towardEnd(distance));
  }

  @override
  void didUpdateWidget(DsSelectionControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _hovered = false;
      _pressed = false;
      _dragDistance = 0;
    }
    if (widget.availability.isDisabled) _focusHighlight = false;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    final focusable = !widget.availability.isDisabled;
    final disabled = widget.availability.isDisabled;
    final label = widget.label;
    final onDragEnd = widget.onDragEnd;

    final double? layer;
    if (enabled && _pressed) {
      layer = DsState.pressed;
    } else if (enabled && _hovered) {
      layer = DsState.hover;
    } else {
      layer = null;
    }

    Widget target = _Target(
      size: widget.targetSize,
      layerOpacity: layer,
      showRing: focusable && _focusHighlight,
      ringShape: widget.ringShape,
      ringColor: widget.ringColor,
      indicator: widget.indicator,
    );
    if (disabled) {
      target = Opacity(opacity: DsState.disabledContent, child: target);
    }
    if (onDragEnd != null && enabled) {
      target = GestureDetector(
        excludeFromSemantics: true,
        onHorizontalDragStart: (_) {
          _dragDistance = 0;
          _setPressed(true);
        },
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        onHorizontalDragCancel: _cancelDrag,
        child: target,
      );
    }

    final content = label == null
        ? target
        : ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: DsSize.touchTargetMobile,
            ),
            child: Row(
              children: [
                target,
                const SizedBox(width: DsSpacing.spacing8),
                Expanded(
                  child: _LabelBlock(
                    label: label,
                    description: widget.description,
                    disabled: disabled,
                  ),
                ),
              ],
            ),
          );

    return MergeSemantics(
      child: Semantics(
        enabled: !disabled,
        readOnly: widget.availability.isReadOnly,
        checked: widget.checked,
        mixed: widget.mixed,
        toggled: widget.toggled,
        inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup,
        label: label == null ? widget.semanticLabel : null,
        onTap: enabled && widget.onActivate != null ? _activate : null,
        child: CallbackShortcuts(
          bindings: focusable ? widget.shortcuts : const {},
          child: FocusableActionDetector(
            enabled: focusable,
            focusNode: widget.focusNode,
            skipTraversal: widget.skipTraversal,
            mouseCursor: enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) => _activate(),
              ),
              ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
                onInvoke: (_) => _activate(),
              ),
            },
            onShowHoverHighlight: (value) => setState(() => _hovered = value),
            onShowFocusHighlight: (value) =>
                setState(() => _focusHighlight = value),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapDown: enabled ? (_) => _setPressed(true) : null,
              onTapUp: enabled ? (_) => _setPressed(false) : null,
              onTapCancel: enabled ? () => _setPressed(false) : null,
              onTap: enabled ? _activate : null,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `Target`: `State Layer`, the indicator and its `Focus Border`.
class _Target extends StatelessWidget {
  const _Target({
    required this.size,
    required this.layerOpacity,
    required this.showRing,
    required this.ringShape,
    required this.ringColor,
    required this.indicator,
  });

  final Size size;
  final double? layerOpacity;
  final bool showRing;
  final OutlinedBorder ringShape;
  final Color ringColor;
  final Widget indicator;

  @override
  Widget build(BuildContext context) {
    final layerOpacity = this.layerOpacity;
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (layerOpacity != null)
            Positioned.fill(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: context.dsColors.onSurface.withValues(
                    alpha: layerOpacity,
                  ),
                ),
              ),
            ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              indicator,
              if (showRing)
                Positioned.fill(
                  left: -DsSpacing.spacing4,
                  top: -DsSpacing.spacing4,
                  right: -DsSpacing.spacing4,
                  bottom: -DsSpacing.spacing4,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: ringShape.copyWith(
                        side: context.dsElevations.focusIndicator.copyWith(
                          color: ringColor,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Figma `Label Block`: `Label` and the optional `Description`, wrapping.
class _LabelBlock extends StatelessWidget {
  const _LabelBlock({
    required this.label,
    required this.description,
    required this.disabled,
  });

  final String label;
  final String? description;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final description = this.description;
    final Widget block = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: text.bodyLarge?.copyWith(color: scheme.onSurface)),
        if (description != null) ...[
          const SizedBox(height: DsSpacing.spacing4),
          Text(
            description,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
    return disabled
        ? Opacity(opacity: DsState.disabledContent, child: block)
        : block;
  }
}
