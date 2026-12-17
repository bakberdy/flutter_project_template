import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives [child] the Figma [width] of a product component when the parent
/// gives no width bound (for example a horizontal list); inside a bounded
/// width it changes nothing, so the component fills its parent.
class ProductFallbackWidth extends SingleChildRenderObjectWidget {
  const ProductFallbackWidth({
    required this.width,
    required super.child,
    super.key,
  });

  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFallbackWidth(width);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFallbackWidth).width = width;
}

class _RenderFallbackWidth extends RenderProxyBox {
  _RenderFallbackWidth(this._width);

  double _width;

  double get width => _width;

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints
      : constraints.copyWith(
          minWidth: constraints.constrainWidth(_width),
          maxWidth: constraints.constrainWidth(_width),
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
