import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/common/feedback/ds_haptics.dart';
import 'package:design_system/src/common/selection/ds_segment.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/SegmentedControl`: a single choice of how content is shown, not
/// navigation between screens.
///
/// The container fills its parent (min 240) on `Surface Container High`
/// with padding 4, gap 4 and Corner/Medium; the 2 to 5 [segments] share
/// the width equally. Items keep the Figma minimum of 80 × 40 (a 48 high
/// target; the selected one on `Surface Bright` with Elevation/1) while it
/// fits; when it does not (for example 5 segments at 320), equal sharing
/// wins and the labels ellipsize instead of overflowing. A tap, Space or
/// Enter on an unselected segment calls [onChanged] with its index; a
/// repeated tap keeps the selection. The control is one Tab stop (the
/// selected segment); while a segment has focus, the left and right arrows
/// (mirrored in RTL) move focus and selection to the neighbouring enabled
/// segment. Screen readers announce the group with [semanticLabel].
class DsSegmentedControl extends StatefulWidget {
  const DsSegmentedControl({
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
    this.enabled = true,
    this.semanticLabel,
    super.key,
  }) : assert(
         segments.length >= 2 && segments.length <= 5,
         'A segmented control has 2 to 5 segments',
       ),
       assert(
         selectedIndex >= 0 && selectedIndex < segments.length,
         'selectedIndex must point to a segment',
       );

  final List<DsSegment> segments;

  /// Figma `Active`.
  final int selectedIndex;

  final ValueChanged<int> onChanged;

  /// Availability of the whole control.
  final bool enabled;

  /// Accessible name of the group.
  final String? semanticLabel;

  @override
  State<DsSegmentedControl> createState() => _DsSegmentedControlState();
}

class _DsSegmentedControlState extends State<DsSegmentedControl> {
  final List<FocusNode> _nodes = [];

  @override
  void initState() {
    super.initState();
    _syncNodes();
  }

  @override
  void didUpdateWidget(DsSegmentedControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _syncNodes() {
    while (_nodes.length < widget.segments.length) {
      _nodes.add(FocusNode(debugLabel: 'DsSegment ${_nodes.length}'));
    }
    while (_nodes.length > widget.segments.length) {
      // Still attached to the old item until this frame rebuilds it.
      final node = _nodes.removeLast();
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
    }
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i != widget.selectedIndex;
    }
  }

  bool _isEnabled(int index) =>
      widget.enabled && widget.segments[index].enabled;

  void _select(int index) {
    if (index == widget.selectedIndex) return;
    DsHaptics.selection();
    widget.onChanged(index);
  }

  /// Selects the next enabled segment in reading order ([step] 1) or the
  /// previous one (-1) from the focused segment.
  void _move(int step) {
    // The shortcuts only fire while one of the segments has focus.
    final focused = _nodes.indexWhere((node) => node.hasFocus);
    if (focused < 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final delta = rtl ? -step : step;
    for (
      var index = focused + delta;
      index >= 0 && index < widget.segments.length;
      index += delta
    ) {
      if (!_isEnabled(index)) continue;
      _nodes[index].requestFocus();
      _select(index);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final segments = widget.segments;
    assert(
      segments[widget.selectedIndex].enabled,
      'selectedIndex must point to an enabled segment',
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _move(1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _move(-1),
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: DsSize.segmentedControlMinWidth,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.dsColors.surfaceContainerHigh,
              borderRadius: DsShape.radiusMedium,
            ),
            child: Padding(
              padding: const EdgeInsets.all(DsSpacing.spacing4),
              child: Row(
                children: [
                  for (var i = 0; i < segments.length; i++) ...[
                    if (i > 0) const SizedBox(width: DsSpacing.spacing4),
                    Expanded(
                      child: _SegmentItem(
                        segment: segments[i],
                        selected: i == widget.selectedIndex,
                        enabled: _isEnabled(i),
                        focusNode: _nodes[i],
                        onTap: () => _select(i),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `Shared/SegmentedControl/Item`: min 80 × 48, padding 12 · 8, gap 8,
/// Corner/Small; selected on `Surface Container Lowest` with an
/// `On Secondary Container` label, otherwise `On Surface Variant`.
class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.segment,
    required this.selected,
    required this.enabled,
    required this.focusNode,
    required this.onTap,
  });

  final DsSegment segment;
  final bool selected;
  final bool enabled;
  final FocusNode focusNode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final color = selected ? scheme.onSurface : scheme.onSurfaceVariant;
    final content = enabled
        ? color
        : color.withValues(alpha: DsState.disabledContent);
    final icon = segment.icon;
    return DsActionFrame(
      style: DsActionStyle(
        background: selected ? scheme.surfaceBright : null,
        shadows: selected && enabled ? context.dsElevations.level1 : const [],
        content: content,
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      ),
      shape: DsShape.shapeSmall,
      enabled: enabled,
      onTap: onTap,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      focusNode: focusNode,
      // A 40 segment inside the 48 track; the target stays 48 high.
      minSize: const Size(DsSize.segmentMinWidth, DsSize.buttonSmall),
      touchTarget: const Size(
        DsSize.segmentMinWidth,
        DsSize.touchTargetMobile,
      ),
      padding: const EdgeInsets.symmetric(horizontal: DsSpacing.spacing8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            DsIcon(icon),
            const SizedBox(width: DsSpacing.spacing8),
          ],
          Flexible(
            child: Text(
              segment.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style:
                  (selected
                          ? context.dsTextEmphasized.labelLarge
                          : context.dsText.labelLarge)
                      ?.copyWith(color: content),
            ),
          ),
        ],
      ),
    );
  }
}
