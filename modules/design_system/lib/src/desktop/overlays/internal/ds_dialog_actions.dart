import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// The `Actions` row of `Desktop/Dialog`: the secondary button at the
/// start and the primary at the end, equal widths with [gap] between them.
/// When a label does not fit its half (Global Rules 12) both buttons stack
/// over the full width, the primary on top. A single button fills the row.
class DsDialogActions extends MultiChildRenderObjectWidget {
  DsDialogActions({
    required Widget primary,
    required this.gap,
    Widget? secondary,
    super.key,
  }) : super(children: [primary, ?secondary]);

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderDialogActions(gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderDialogActions)
      ..gap = gap
      ..textDirection = Directionality.of(context);
  }
}

class _ActionsParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderDialogActions extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ActionsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ActionsParentData> {
  _RenderDialogActions(this._gap, this._textDirection);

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
    if (child.parentData is! _ActionsParentData) {
      child.parentData = _ActionsParentData();
    }
  }

  List<RenderBox> get _children => getChildrenAsList();

  /// Whether every button fits half of [width] with its full label.
  bool _fitsInRow(double width) {
    final children = _children;
    if (children.length < 2 || !width.isFinite) return true;
    final half = (width - _gap) / 2;
    return children.every(
      (child) => child.getMaxIntrinsicWidth(double.infinity) <= half,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) => _children.fold(
    0,
    (width, child) => math.max(width, child.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final children = _children;
    final widest = children.fold<double>(
      0,
      (width, child) => math.max(width, child.getMaxIntrinsicWidth(height)),
    );
    return widest * children.length + _gap * (children.length - 1);
  }

  double _height(double width, double Function(RenderBox, double) measure) {
    final children = _children;
    if (_fitsInRow(width)) {
      final half = children.length < 2 ? width : (width - _gap) / 2;
      return children.fold(0, (h, child) => math.max(h, measure(child, half)));
    }
    return children.fold<double>(0, (h, child) => h + measure(child, width)) +
        _gap * (children.length - 1);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() => size = _layout(constraints, dry: false);

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final children = _children;
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    if (children.isEmpty) return constraints.constrain(Size(width, 0));

    Size place(RenderBox child, BoxConstraints c, Offset offset) {
      if (dry) return child.getDryLayout(c);
      child.layout(c, parentUsesSize: true);
      (child.parentData as _ActionsParentData?)?.offset = offset;
      return child.size;
    }

    if (children.length == 1) {
      final s = place(
        children.single,
        BoxConstraints.tightFor(width: width),
        Offset.zero,
      );
      return constraints.constrain(Size(width, s.height));
    }

    final primary = children.first;
    final secondary = children.last;
    if (_fitsInRow(width)) {
      final half = (width - _gap) / 2;
      final c = BoxConstraints.tightFor(width: half);
      final rtl = _textDirection == TextDirection.rtl;
      // Secondary at the start, primary at the end.
      final secondaryX = rtl ? half + _gap : 0.0;
      final primaryX = rtl ? 0.0 : half + _gap;
      final a = place(secondary, c, Offset(secondaryX, 0));
      final b = place(primary, c, Offset(primaryX, 0));
      final height = math.max(a.height, b.height);
      if (!dry) {
        // Centre the shorter button on the row.
        for (final child in [primary, secondary]) {
          final data = child.parentData as _ActionsParentData?;
          if (data == null) continue;
          data.offset = Offset(
            data.offset.dx,
            (height - child.size.height) / 2,
          );
        }
      }
      return constraints.constrain(Size(width, height));
    }

    final c = BoxConstraints.tightFor(width: width);
    final top = place(primary, c, Offset.zero);
    final bottom = place(secondary, c, Offset(0, top.height + _gap));
    return constraints.constrain(
      Size(width, top.height + _gap + bottom.height),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
