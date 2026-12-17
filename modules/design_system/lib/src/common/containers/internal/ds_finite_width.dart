import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Passes its constraints through, except that an unbounded width becomes
/// [fallback]: components that fill the width (containers, banners, linear
/// progress, dividers, skeletons) then get a finite Figma width inside a
/// `Row` or a horizontal list instead of failing. Intrinsic sizes come from
/// the child, so `IntrinsicWidth` / `IntrinsicHeight` keep working.
class DsFiniteWidth extends SingleChildRenderObjectWidget {
  const DsFiniteWidth({
    required this.fallback,
    required super.child,
    super.key,
  });

  final double fallback;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFiniteWidth(fallback);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFiniteWidth).fallback = fallback;
}

class _RenderFiniteWidth extends RenderProxyBox {
  _RenderFiniteWidth(this._fallback);

  double _fallback;

  double get fallback => _fallback;

  set fallback(double value) {
    if (value == _fallback) return;
    _fallback = value;
    markNeedsLayout();
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints
      : constraints.copyWith(
          maxWidth: math.max(constraints.minWidth, _fallback),
        );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      child.getDryLayout(_childConstraints(constraints)),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
  }
}
