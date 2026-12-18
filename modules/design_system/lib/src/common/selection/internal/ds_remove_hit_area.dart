import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives the remove glyph of `Shared/Chip/Input` a [minSize] hit area that
/// starts at the glyph's start edge and extends toward the chip's end and
/// beyond it, never over the label, without changing any layout.
///
/// A tap in that area is sent straight to the render object of
/// [targetKey] (at the nearest point inside it), so neither the chip's
/// clip nor the chip's own tap handler sees it. Every other tap goes to
/// [child] as usual.
class DsRemoveHitArea extends SingleChildRenderObjectWidget {
  const DsRemoveHitArea({
    required this.targetKey,
    required Widget super.child,
    this.minSize = const Size.square(DsSize.touchTargetMobile),
    super.key,
  });

  final GlobalKey targetKey;
  final Size minSize;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRemoveHitArea(
    targetKey: targetKey,
    minSize: minSize,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderRemoveHitArea)
      ..targetKey = targetKey
      ..minSize = minSize
      ..textDirection = Directionality.of(context);
  }
}

class _RenderRemoveHitArea extends RenderProxyBox {
  _RenderRemoveHitArea({
    required this.targetKey,
    required this.minSize,
    required this.textDirection,
  });

  GlobalKey targetKey;
  Size minSize;
  TextDirection textDirection;

  RenderBox? get _target {
    final target = targetKey.currentContext?.findRenderObject();
    return target is RenderBox && target.attached && target.hasSize
        ? target
        : null;
  }

  /// The hit area of the target in this box's coordinates.
  Rect _areaOf(RenderBox target, Offset origin) {
    final glyph = origin & target.size;
    final top = glyph.center.dy - minSize.height / 2;
    final left = textDirection == TextDirection.ltr
        ? glyph.left
        : glyph.right - minSize.width;
    return Rect.fromLTWH(left, top, minSize.width, minSize.height);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final target = _target;
    if (target != null) {
      final origin = target.localToGlobal(Offset.zero, ancestor: this);
      if (_areaOf(target, origin).contains(position)) {
        final hit = result.addWithPaintOffset(
          offset: origin,
          position: position,
          hitTest: (result, inside) => target.hitTest(
            result,
            position: Offset(
              // `Size.contains` excludes the far edges.
              inside.dx.clamp(0, target.size.width - precisionErrorTolerance),
              inside.dy.clamp(0, target.size.height - precisionErrorTolerance),
            ),
          ),
        );
        if (hit) result.add(BoxHitTestEntry(this, position));
        return hit;
      }
    }
    final child = this.child;
    if (child == null || size.isEmpty) return false;
    // The chip's own touch target widens it further; let it decide.
    final hit = child.hitTest(result, position: position);
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }
}
