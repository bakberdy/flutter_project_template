import 'dart:math' as math;

import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The parts of the `Desktop/TableHeader` title row.
enum DsTableTitleSlot { title, description, actions }

/// Lays out the title row of a `DsTableHeader`: the [title] line (the
/// heading and its record count) with the [description] under it (gap 4) at
/// the start, and the [actions] flush with the end (gap 12).
///
/// The title line keeps the width its text needs; the actions get the rest
/// of the row and wrap inside it only when they do not fit there, still at
/// the end. When even the widest action does not fit next to the title, the
/// actions drop under the heading (gap 12), at the end, and take at most the
/// full width. The description wraps in the width the actions leave.
class DsTableTitleLayout
    extends SlottedMultiChildRenderObjectWidget<DsTableTitleSlot, RenderBox> {
  const DsTableTitleLayout({
    this.title,
    this.description,
    this.actions,
    this.titleSpacing = 0,
    super.key,
  });

  final Widget? title;
  final Widget? description;
  final Widget? actions;

  /// The gaps between the parts of a [title] that is a `Wrap`, which its
  /// intrinsic width leaves out.
  final double titleSpacing;

  @override
  Iterable<DsTableTitleSlot> get slots => DsTableTitleSlot.values;

  @override
  Widget? childForSlot(DsTableTitleSlot slot) => switch (slot) {
    DsTableTitleSlot.title => title,
    DsTableTitleSlot.description => description,
    DsTableTitleSlot.actions => actions,
  };

  @override
  RenderDsTableTitleLayout createRenderObject(BuildContext context) =>
      RenderDsTableTitleLayout(Directionality.of(context), titleSpacing);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderDsTableTitleLayout renderObject,
  ) {
    renderObject
      ..textDirection = Directionality.of(context)
      ..titleSpacing = titleSpacing;
  }
}

/// The render box of [DsTableTitleLayout].
class RenderDsTableTitleLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<DsTableTitleSlot, RenderBox> {
  RenderDsTableTitleLayout(this._textDirection, this._titleSpacing);

  static const double _gap = DsSpacing.spacing12;
  static const double _headingGap = DsSpacing.spacing4;

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double get titleSpacing => _titleSpacing;
  double _titleSpacing;
  set titleSpacing(double value) {
    if (_titleSpacing == value) return;
    _titleSpacing = value;
    markNeedsLayout();
  }

  RenderBox? get _title => childForSlot(DsTableTitleSlot.title);
  RenderBox? get _description => childForSlot(DsTableTitleSlot.description);
  RenderBox? get _actions => childForSlot(DsTableTitleSlot.actions);

  bool get _hasHeading => _title != null || _description != null;

  @override
  Iterable<RenderBox> get children => [?_title, ?_description, ?_actions];

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    math.max(
      _title?.getMinIntrinsicWidth(double.infinity) ?? 0,
      _description?.getMinIntrinsicWidth(double.infinity) ?? 0,
    ),
    _actions?.getMinIntrinsicWidth(double.infinity) ?? 0,
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final heading = math.max(
      (_title?.getMaxIntrinsicWidth(double.infinity) ?? 0) + _titleSpacing,
      _description?.getMaxIntrinsicWidth(double.infinity) ?? 0,
    );
    final actions = _actions?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    final gap = _hasHeading && _actions != null ? _gap : 0;
    return heading + gap + actions;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final layout = _layout(constraints, ChildLayoutHelper.layoutChild);
    size = layout.size;
    _place(_title, layout.titleOffset, layout.titleWidth);
    _place(_description, layout.descriptionOffset, layout.descriptionWidth);
    _place(_actions, layout.actionsOffset, layout.actionsWidth);
  }

  /// Positions [child] at [offset], measured from the start edge.
  void _place(RenderBox? child, Offset offset, double width) {
    if (child == null) return;
    final dx = textDirection == TextDirection.ltr
        ? offset.dx
        : size.width - offset.dx - width;
    final data = child.parentData;
    if (data is BoxParentData) data.offset = Offset(dx, offset.dy);
  }

  _TitleLayout _layout(BoxConstraints constraints, ChildLayouter layoutChild) {
    final width = constraints.maxWidth;
    final title = _title;
    final description = _description;
    final actions = _actions;

    // The title line asks for its full width first; the actions get what
    // is left, unless not even the widest action fits there.
    final titleWidth = title == null
        ? 0.0
        : math.min(
            title.getMaxIntrinsicWidth(double.infinity) + _titleSpacing,
            width,
          );
    final besideWidth = _hasHeading ? width - _gap - titleWidth : width;
    final widestAction = actions?.getMinIntrinsicWidth(double.infinity) ?? 0;
    final beside = actions == null || besideWidth >= widestAction;

    var actionsSize = Size.zero;
    if (actions != null) {
      actionsSize = layoutChild(
        actions,
        BoxConstraints(maxWidth: math.max(0, beside ? besideWidth : width)),
      );
    }
    final headingWidth = beside && actions != null && _hasHeading
        ? math.max(0, width - _gap - actionsSize.width).toDouble()
        : width;

    final headingConstraints = BoxConstraints(maxWidth: headingWidth);
    final titleSize = title == null
        ? Size.zero
        : layoutChild(title, headingConstraints);
    final descriptionSize = description == null
        ? Size.zero
        : layoutChild(description, headingConstraints);
    final headingHeight =
        titleSize.height +
        (title != null && description != null ? _headingGap : 0) +
        descriptionSize.height;
    final descriptionTop = headingHeight - descriptionSize.height;

    if (beside) {
      final height = math.max(headingHeight, actionsSize.height);
      final headingTop = (height - headingHeight) / 2;
      return _TitleLayout(
        size: constraints.constrain(Size(width, height)),
        titleOffset: Offset(0, headingTop),
        titleWidth: titleSize.width,
        descriptionOffset: Offset(0, headingTop + descriptionTop),
        descriptionWidth: descriptionSize.width,
        actionsOffset: Offset(
          width - actionsSize.width,
          (height - actionsSize.height) / 2,
        ),
        actionsWidth: actionsSize.width,
      );
    }
    final actionsTop = headingHeight + _gap;
    return _TitleLayout(
      size: constraints.constrain(
        Size(width, actionsTop + actionsSize.height),
      ),
      titleOffset: Offset.zero,
      titleWidth: titleSize.width,
      descriptionOffset: Offset(0, descriptionTop),
      descriptionWidth: descriptionSize.width,
      actionsOffset: Offset(width - actionsSize.width, actionsTop),
      actionsWidth: actionsSize.width,
    );
  }

  static Offset _offsetOf(RenderBox child) {
    final data = child.parentData;
    return data is BoxParentData ? data.offset : Offset.zero;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + _offsetOf(child),
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: _offsetOf(child),
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

@immutable
class _TitleLayout {
  const _TitleLayout({
    required this.size,
    required this.titleOffset,
    required this.titleWidth,
    required this.descriptionOffset,
    required this.descriptionWidth,
    required this.actionsOffset,
    required this.actionsWidth,
  });

  final Size size;
  final Offset titleOffset;
  final double titleWidth;
  final Offset descriptionOffset;
  final double descriptionWidth;
  final Offset actionsOffset;
  final double actionsWidth;
}
