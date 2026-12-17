import 'dart:math' as math;

import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// `Bulk Actions` of `Desktop/Table` with a selection (draft A, compact
/// bar): one row of min height 56 on `Secondary Container`, Corner/Small,
/// padding start 8 · end 12, gap 8, centred vertically.
///
/// A 40 dp text icon button (close) calls [onClear]; the [label] fills
/// the remaining space (`label/large` `On Secondary Container`, a live
/// region); the [actions] (`Shared/Button/Outlined` Small) hug their
/// labels at the end of the row and are never stretched. Only when they
/// do not fit next to the label do they wrap onto lines under it.
class DsTableBulkBar extends StatelessWidget {
  const DsTableBulkBar({
    required this.label,
    required this.actions,
    required this.onClear,
    super.key,
  });

  final String label;
  final List<Widget> actions;

  /// Clears the selection.
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return Container(
      constraints: const BoxConstraints(minHeight: DsSize.tableBulkBar),
      padding: const EdgeInsetsDirectional.only(
        start: DsSpacing.spacing8,
        end: DsSpacing.spacing12,
        top: DsSpacing.spacing8,
        bottom: DsSpacing.spacing8,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: DsShape.radiusSmall,
      ),
      child: _BulkBarLayout(
        gap: DsSpacing.spacing8,
        textDirection: Directionality.of(context),
        children: [
          DsIconButton(
            icon: DsIcons.close,
            type: DsButtonType.text,
            size: DsButtonSize.small,
            semanticLabel: context.designL10n.tableClearSelection,
            onPressed: onClear,
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              label,
              style: context.dsText.labelLarge?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// Lays out `[leading, label, ...actions]`: on one row when the actions,
/// at their natural widths, fit next to the leading button and the
/// single-line label; otherwise the actions flow onto lines under the
/// label. Every action gets at most its natural width, so an expanding
/// button hugs its label.
class _BulkBarLayout extends MultiChildRenderObjectWidget {
  const _BulkBarLayout({
    required this.gap,
    required this.textDirection,
    required super.children,
  });

  final double gap;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBulkBar(gap, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderBulkBar renderObject) {
    renderObject
      ..gap = gap
      ..textDirection = textDirection;
  }
}

class _BulkBarParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderBulkBar extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BulkBarParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BulkBarParentData> {
  _RenderBulkBar(this._gap, this._textDirection);

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BulkBarParentData) {
      child.parentData = _BulkBarParentData();
    }
  }

  List<RenderBox> get _children {
    final result = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      result.add(child);
      child = childAfter(child);
    }
    return result;
  }

  /// Sizes the bar for [constraints]; with [position] also places the
  /// children (a real layout), otherwise only measures them (dry layout).
  Size _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    required bool position,
  }) {
    final children = _children;
    if (children.length < 2) return constraints.smallest;
    final leading = children[0];
    final label = children[1];
    final actions = children.sublist(2);

    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);

    final leadingSize = layoutChild(
      leading,
      BoxConstraints(maxWidth: width),
    );
    final labelStart = leadingSize.width + gap;

    final naturals = [
      for (final action in actions)
        action.getMaxIntrinsicWidth(double.infinity),
    ];
    final actionsWidth = actions.isEmpty
        ? 0.0
        : naturals.fold<double>(0, (a, b) => a + b) +
              gap * (actions.length - 1);
    final labelNatural = label.getMaxIntrinsicWidth(double.infinity);
    final inline =
        actions.isEmpty ||
        labelStart + labelNatural + gap + actionsWidth <= width;

    final offsets = <RenderBox, Offset>{};
    double height;
    if (inline) {
      final labelWidth = math
          .max(
            0,
            width - labelStart - (actions.isEmpty ? 0 : gap + actionsWidth),
          )
          .toDouble();
      final labelSize = layoutChild(
        label,
        BoxConstraints(maxWidth: labelWidth),
      );
      final actionSizes = [
        for (var i = 0; i < actions.length; i++)
          layoutChild(actions[i], BoxConstraints(maxWidth: naturals[i])),
      ];
      height = constraints.constrainHeight(
        [
          leadingSize.height,
          labelSize.height,
          ...actionSizes.map((s) => s.height),
        ].fold<double>(0, math.max),
      );
      double centred(Size size) => (height - size.height) / 2;
      offsets[leading] = Offset(0, centred(leadingSize));
      offsets[label] = Offset(labelStart, centred(labelSize));
      var x = width - actionsWidth;
      for (var i = 0; i < actions.length; i++) {
        offsets[actions[i]] = Offset(x, centred(actionSizes[i]));
        x += actionSizes[i].width + gap;
      }
    } else {
      final available = math.max(0, width - labelStart).toDouble();
      final labelSize = layoutChild(
        label,
        BoxConstraints(maxWidth: available),
      );
      final firstLine = math.max(leadingSize.height, labelSize.height);
      offsets[leading] = Offset(0, (firstLine - leadingSize.height) / 2);
      offsets[label] = Offset(labelStart, (firstLine - labelSize.height) / 2);

      // The actions flow under the label, start-aligned with it.
      var y = firstLine + gap;
      var x = 0.0;
      var lineHeight = 0.0;
      final line = <RenderBox, (double, Size)>{};
      void closeLine() {
        for (final MapEntry(key: action, value: (dx, size)) in line.entries) {
          offsets[action] = Offset(
            labelStart + dx,
            y + (lineHeight - size.height) / 2,
          );
        }
        y += lineHeight + gap;
        x = 0;
        lineHeight = 0;
        line.clear();
      }

      for (var i = 0; i < actions.length; i++) {
        final size = layoutChild(
          actions[i],
          BoxConstraints(maxWidth: math.min(naturals[i], available)),
        );
        if (line.isNotEmpty && x + size.width > available) closeLine();
        line[actions[i]] = (x, size);
        x += size.width + gap;
        lineHeight = math.max(lineHeight, size.height);
      }
      closeLine();
      height = constraints.constrainHeight(y - gap);
    }

    final size = constraints.constrain(Size(width, height));
    if (position) {
      for (final MapEntry(key: child, value: offset) in offsets.entries) {
        if (child.parentData case final _BulkBarParentData data) {
          data.offset = textDirection == TextDirection.ltr
              ? offset
              : Offset(size.width - offset.dx - child.size.width, offset.dy);
        }
      }
    }
    return size;
  }

  @override
  void performLayout() {
    size = _layout(
      constraints,
      ChildLayoutHelper.layoutChild,
      position: true,
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild, position: false);

  @override
  double computeMinIntrinsicWidth(double height) {
    final children = _children;
    if (children.isEmpty) return 0;
    final widest = children
        .skip(1)
        .map((c) => c.getMinIntrinsicWidth(double.infinity))
        .fold<double>(0, math.max);
    return children.first.getMaxIntrinsicWidth(double.infinity) + gap + widest;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final children = _children;
    if (children.isEmpty) return 0;
    return children
            .map((c) => c.getMaxIntrinsicWidth(double.infinity))
            .fold<double>(0, (a, b) => a + b) +
        gap * (children.length - 1);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
