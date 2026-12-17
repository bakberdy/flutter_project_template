import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Figma layer `Touch Target`: widens the hit area of [child] to at least
/// [minSize] around its centre without changing its layout size.
///
/// Without [minSize] the area follows Figma Global Rules 12, A4:
/// 48 × 48 on touch platforms, 24 × 24 on pointer platforms (see
/// [DsSize.touchTargetFor]).
///
/// A tap that lands in the widened area is passed to [child] at the nearest
/// point inside it, so the visual box of a Small button (40 high) or a Link
/// (24 high) stays the Figma size while the target stays 48 × 48. The area
/// only reaches as far as the ancestors that are hit-tested around it.
///
/// The target also owns the semantics node of [child] and reports the
/// widened area as its bounds, so screen readers and the tap-target
/// guidelines see the same 48 × 48 as a finger. Annotations below it merge
/// into that node: a [Semantics] inside is not a container.
class DsTouchTarget extends SingleChildRenderObjectWidget {
  const DsTouchTarget({
    required Widget super.child,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    this.widensHitTest = true,
    super.key,
  });

  /// Null takes the platform minimum.
  final Size? minSize;

  Size get _resolvedMinSize =>
      minSize ?? Size.square(DsSize.touchTargetFor(defaultTargetPlatform));

  /// Where [child] sits in the widened area: the centre by default;
  /// `centerStart` widens toward the end only.
  final AlignmentGeometry alignment;

  /// Whether taps in the widened area reach [child]. False when an
  /// ancestor routes those taps instead (the remove glyph of an input
  /// chip); the area then only sets the semantics bounds.
  final bool widensHitTest;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTouchTarget(
    minSize: _resolvedMinSize,
    alignment: alignment.resolve(
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    ),
    widensHitTest: widensHitTest,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTouchTarget)
      ..minSize = _resolvedMinSize
      ..alignment = alignment.resolve(
        Directionality.maybeOf(context) ?? TextDirection.ltr,
      )
      ..widensHitTest = widensHitTest;
  }
}

class _RenderTouchTarget extends RenderProxyBox {
  _RenderTouchTarget({
    required this.minSize,
    required this.alignment,
    required this.widensHitTest,
  });

  Size minSize;
  Alignment alignment;
  bool widensHitTest;

  @override
  Rect get semanticBounds => _hitRect;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
  }

  Rect get _hitRect {
    final dx = (minSize.width - size.width).clamp(0, double.infinity);
    final dy = (minSize.height - size.height).clamp(0, double.infinity);
    final x = alignment.x;
    final y = alignment.y;
    return Rect.fromLTRB(
      -dx * (1 + x) / 2,
      -dy * (1 + y) / 2,
      size.width + dx * (1 - x) / 2,
      size.height + dy * (1 - y) / 2,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // A collapsed box has nothing to forward the tap to.
    if (size.isEmpty) return false;
    final area = widensHitTest ? _hitRect : Offset.zero & size;
    if (!area.contains(position)) return false;
    final child = this.child;
    if (child == null) return false;
    final inside = Offset(
      // `Size.contains` excludes the far edges.
      position.dx.clamp(0, size.width - precisionErrorTolerance),
      position.dy.clamp(0, size.height - precisionErrorTolerance),
    );
    final hit = result.addWithRawTransform(
      transform: null,
      position: inside,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }
}
