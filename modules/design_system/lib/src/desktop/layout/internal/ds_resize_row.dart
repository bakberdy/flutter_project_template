// The private fields back setters that mark the layout dirty.
// ignore_for_file: prefer_initializing_formals
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A row of fixed-width children for the resizable layouts (`Desktop/
/// SplitPane`, a resizable `Desktop/ResizablePanel`).
///
/// Child `i` is laid out [widths]`[i]` wide, in reading order (mirrored in
/// RTL). The child at [stretchIndex] (the resize handle) takes the row's
/// full height; the others fill a bounded height, or hug their content
/// under an unbounded one, the row then taking the tallest of them. The
/// children keep their order for paint, hit testing, semantics and focus
/// traversal, so the handle sits between the panes for screen readers and
/// Tab — which a `Stack` with a positioned handle would not give, and an
/// `IntrinsicHeight` would measure wrongly (wrapping text, animations).
class DsResizeRow extends MultiChildRenderObjectWidget {
  const DsResizeRow({
    required this.widths,
    required this.stretchIndex,
    required super.children,
    super.key,
  });

  final List<double> widths;
  final int stretchIndex;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderResizeRow(
    widths: widths,
    stretchIndex: stretchIndex,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderResizeRow)
      ..widths = widths
      ..stretchIndex = stretchIndex
      ..textDirection = Directionality.of(context);
  }
}

class _ResizeRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderResizeRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ResizeRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ResizeRowParentData> {
  _RenderResizeRow({
    required List<double> widths,
    required int stretchIndex,
    required TextDirection textDirection,
  }) : _widths = widths,
       _stretchIndex = stretchIndex,
       _textDirection = textDirection;

  List<double> _widths;
  List<double> get widths => _widths;
  set widths(List<double> value) {
    if (listEquals(value, _widths)) return;
    _widths = value;
    markNeedsLayout();
  }

  int _stretchIndex;
  int get stretchIndex => _stretchIndex;
  set stretchIndex(int value) {
    if (value == _stretchIndex) return;
    _stretchIndex = value;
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
    if (child.parentData is! _ResizeRowParentData) {
      child.parentData = _ResizeRowParentData();
    }
  }

  double _width(int index) => index < _widths.length ? _widths[index] : 0;

  @override
  void performLayout() {
    final bounded = constraints.hasBoundedHeight;
    var height = bounded ? constraints.maxHeight : 0.0;
    var index = 0;
    var child = firstChild;
    while (child != null) {
      if (index != _stretchIndex) {
        final width = _width(index);
        child.layout(
          bounded
              ? BoxConstraints.tightFor(width: width, height: height)
              : BoxConstraints.tightFor(width: width),
          parentUsesSize: true,
        );
        if (!bounded) height = math.max(height, child.size.height);
      }
      child = childAfter(child);
      index++;
    }
    height = constraints.constrainHeight(height);
    final total = _widths.fold<double>(0, (sum, width) => sum + width);
    size = constraints.constrain(Size(total, height));

    var x = 0.0;
    index = 0;
    child = firstChild;
    while (child != null) {
      final width = _width(index);
      if (index == _stretchIndex) {
        child.layout(BoxConstraints.tightFor(width: width, height: height));
      }
      (child.parentData as _ResizeRowParentData?)?.offset = Offset(
        _textDirection == TextDirection.rtl ? size.width - x - width : x,
        0,
      );
      x += width;
      child = childAfter(child);
      index++;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
