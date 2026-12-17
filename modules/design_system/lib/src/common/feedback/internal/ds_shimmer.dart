import 'package:design_system/src/common/feedback/ds_shimmer_scope.dart';
import 'package:design_system/src/common/feedback/internal/ds_loop.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:material_ui/material_ui.dart';

/// Opacity the skeleton bones fall to where the shimmer passes.
const double _shimmerTrough = 0.4;

/// The optional runtime shimmer of `Shared/Skeleton`: a soft band that
/// sweeps across [child] in the reading direction and dims the bones it
/// passes, keeping their colours. Under reduced motion the bones stay
/// still and fully drawn. Inside a `DsShimmerScope` it follows the
/// scope's clock.
class DsShimmer extends StatelessWidget {
  const DsShimmer({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mask = context.dsColors.onSurface;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return DsLoop(
      shared: DsShimmerScope.maybeOf(context),
      // A phase outside the bounds: no band is visible.
      staticPhase: -1,
      builder: (context, phase) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => LinearGradient(
          colors: [
            mask,
            mask.withValues(alpha: _shimmerTrough),
            mask,
          ],
          transform: _SlidingGradient(rtl ? 1 - phase : phase),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

/// Moves the gradient from one bounds width before the box to one after.
class _SlidingGradient extends GradientTransform {
  const _SlidingGradient(this.phase);

  final double phase;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (2 * phase - 1), 0, 0);
}
