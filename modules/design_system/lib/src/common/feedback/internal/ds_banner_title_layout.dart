import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// The `Content=Title` row of `Shared/Banner`: the title and actions side
/// by side (title first, actions at the end, both centred vertically,
/// [spacing] apart) when the title fits on one line beside the actions;
/// otherwise the title takes the full width and wraps, and the actions
/// sit [runSpacing] below it at the end.
///
/// Decides from the children's intrinsic widths during layout, so it needs
/// no `LayoutBuilder` and reports intrinsic sizes itself.
class DsBannerTitleLayout extends MultiChildRenderObjectWidget {
  DsBannerTitleLayout({
    required Widget title,
    required Widget actions,
    required this.spacing,
    required this.runSpacing,
    super.key,
  }) : super(children: [title, actions]);

  final double spacing;
  final double runSpacing;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTitleLayout(
    spacing: spacing,
    runSpacing: runSpacing,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTitleLayout)
      ..spacing = spacing
      ..runSpacing = runSpacing
      ..textDirection = Directionality.of(context);
  }
}

class _TitleLayoutParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleLayoutParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleLayoutParentData> {
  _RenderTitleLayout({
    required this._spacing,
    required this._runSpacing,
    required this._textDirection,
  });

  double _spacing;
  double get spacing => _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _runSpacing;
  double get runSpacing => _runSpacing;
  set runSpacing(double value) {
    if (value == _runSpacing) return;
    _runSpacing = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  // The widget always gives exactly two children.
  RenderBox get _title => firstChild ?? (throw StateError('No title'));
  RenderBox get _actions => lastChild ?? (throw StateError('No actions'));

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleLayoutParentData) {
      child.parentData = _TitleLayoutParentData();
    }
  }

  double get _rowWidth =>
      _title.getMaxIntrinsicWidth(double.infinity) +
      spacing +
      _actions.getMaxIntrinsicWidth(double.infinity);

  bool _fits(double width) => _rowWidth <= width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _title.getMinIntrinsicWidth(double.infinity),
    _actions.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _rowWidth;

  double _height(double width, {required bool max}) {
    double of(RenderBox child, double w) =>
        max ? child.getMaxIntrinsicHeight(w) : child.getMinIntrinsicHeight(w);
    if (_fits(width)) {
      final actionsWidth = _actions.getMaxIntrinsicWidth(double.infinity);
      return math.max(
        of(_title, math.max(0, width - spacing - actionsWidth)),
        of(_actions, actionsWidth),
      );
    }
    return of(_title, width) + runSpacing + of(_actions, width);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height(width, max: false);

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width, max: true);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild, place: false);

  @override
  void performLayout() {
    size = _layout(constraints, ChildLayoutHelper.layoutChild, place: true);
  }

  Size _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    required bool place,
  }) {
    final maxWidth = constraints.maxWidth;
    final rtl = textDirection == TextDirection.rtl;
    if (_fits(maxWidth)) {
      final actions = layoutChild(
        _actions,
        BoxConstraints(maxWidth: maxWidth),
      );
      final width = maxWidth.isFinite ? maxWidth : _rowWidth;
      final title = layoutChild(
        _title,
        BoxConstraints(
          maxWidth: math.max(0, width - spacing - actions.width),
        ),
      );
      final height = math.max(title.height, actions.height);
      final result = constraints.constrain(Size(width, height));
      if (place) {
        _place(
          _title,
          rtl ? result.width - title.width : 0,
          (result.height - title.height) / 2,
        );
        _place(
          _actions,
          rtl ? 0 : result.width - actions.width,
          (result.height - actions.height) / 2,
        );
      }
      return result;
    }
    final title = layoutChild(_title, BoxConstraints(maxWidth: maxWidth));
    final actions = layoutChild(_actions, BoxConstraints(maxWidth: maxWidth));
    final result = constraints.constrain(
      Size(maxWidth, title.height + runSpacing + actions.height),
    );
    if (place) {
      _place(_title, rtl ? result.width - title.width : 0, 0);
      _place(
        _actions,
        rtl ? 0 : result.width - actions.width,
        title.height + runSpacing,
      );
    }
    return result;
  }

  void _place(RenderBox child, double x, double y) =>
      (child.parentData as _TitleLayoutParentData?)?.offset = Offset(x, y);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
