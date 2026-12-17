import 'package:design_system/src/desktop/layout/internal/ds_resize_handle.dart';
import 'package:design_system/src/desktop/layout/internal/ds_resize_row.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Ratio` of `Desktop/SplitPane`: the share of the leading
/// pane. "Left" is the leading side (the right one in RTL).
enum DsSplitPaneRatio {
  /// 559 of 860 in Figma.
  leftWide(0.65),

  balanced(0.5),

  rightWide(0.35);

  const DsSplitPaneRatio(this.leadingFraction);

  /// Share of the leading pane in the width left after the handle.
  final double leadingFraction;
}

/// `Desktop/SplitPane` of page `02 — Base · Desktop`: two panes side by
/// side with a resize handle between them.
///
/// The [leading] and [trailing] panes (Figma `Leading Panel` / `Trailing
/// Panel`, usually `DsResizablePanel`s) share the width minus the 24 dp
/// handle; [ratio] gives the initial split (Figma `Ratio`), and a new
/// [ratio] resets it. The user resizes by dragging the handle or, with
/// keyboard focus on it, with ← / → (16 dp, mirrored in RTL), Home (the
/// leading pane at its minimum) and End (at its maximum); the leading pane
/// stays between [minLeadingWidth] and the width that leaves
/// [minTrailingWidth] to the other pane. [onRatioChanged] reports the new
/// leading share. Screen readers hear the handle as a slider named
/// "Resize panes" with the leading share in percent.
///
/// With a bounded height the panes fill it; with an unbounded height each
/// pane hugs its content and the handle spans the taller one. When the
/// width cannot hold both minimum panes and the handle, the panes stack
/// (leading above trailing, gap 8) without a handle.
class DsSplitPane extends StatefulWidget {
  const DsSplitPane({
    required this.leading,
    required this.trailing,
    this.ratio = DsSplitPaneRatio.leftWide,
    this.minLeadingWidth = DsSize.splitPaneMinPane,
    this.minTrailingWidth = DsSize.splitPaneMinPane,
    this.onRatioChanged,
    super.key,
  }) : assert(
         minLeadingWidth >= 0 && minTrailingWidth >= 0,
         'minimum pane widths are not negative',
       );

  /// Figma `Leading Panel`.
  final Widget leading;

  /// Figma `Trailing Panel`.
  final Widget trailing;

  /// Figma `Ratio`: the initial split.
  final DsSplitPaneRatio ratio;

  final double minLeadingWidth;
  final double minTrailingWidth;

  /// The leading pane's new share (0–1) of the width after the handle.
  final ValueChanged<double>? onRatioChanged;

  @override
  State<DsSplitPane> createState() => _DsSplitPaneState();
}

class _DsSplitPaneState extends State<DsSplitPane> {
  late double _fraction = widget.ratio.leadingFraction;

  @override
  void didUpdateWidget(DsSplitPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ratio != widget.ratio) {
      _fraction = widget.ratio.leadingFraction;
    }
  }

  void _setLeading(double leading, double available) {
    if (available <= 0) return;
    final fraction = leading / available;
    if (fraction == _fraction) return;
    setState(() => _fraction = fraction);
    widget.onRatioChanged?.call(fraction);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : DsSize.splitPaneDefaultWidth;
      final available = width - DsSize.resizeHandle;
      final min = widget.minLeadingWidth;
      final max = available - widget.minTrailingWidth;
      final boundedHeight = constraints.hasBoundedHeight;

      if (max < min) {
        return SizedBox(
          width: width,
          child: _Stacked(
            leading: widget.leading,
            trailing: widget.trailing,
            fill: boundedHeight,
          ),
        );
      }

      final leading = (_fraction * available).clamp(min, max);
      // Leading pane, handle, trailing pane — in this order for paint,
      // semantics and Tab; the handle spans the row's height.
      return DsResizeRow(
        widths: [leading, DsSize.resizeHandle, available - leading],
        stretchIndex: 1,
        children: [
          widget.leading,
          DsResizeHandle(
            semanticLabel: context.designL10n.splitPaneResize,
            value: leading,
            min: min,
            max: max,
            percentOf: available,
            onChanged: (value) => _setLeading(value, available),
          ),
          widget.trailing,
        ],
      );
    },
  );
}

/// Both panes in a column (gap 8) when the width cannot hold them side by
/// side; with a bounded height they share it equally.
class _Stacked extends StatelessWidget {
  const _Stacked({
    required this.leading,
    required this.trailing,
    required this.fill,
  });

  final Widget leading;
  final Widget trailing;
  final bool fill;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
    spacing: DsSpacing.spacing8,
    children: fill
        ? [Expanded(child: leading), Expanded(child: trailing)]
        : [leading, trailing],
  );
}
