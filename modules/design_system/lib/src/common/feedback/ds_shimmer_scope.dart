import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:material_ui/material_ui.dart';

/// One clock for every `DsSkeleton` shimmer below it, so the bones of a
/// loading screen sweep together instead of each on its own phase. A
/// shimmer without a scope runs its own clock. The clock stops when the
/// platform asks for reduced motion.
class DsShimmerScope extends StatefulWidget {
  const DsShimmerScope({required this.child, super.key});

  final Widget child;

  /// The shared shimmer phase (0–1) above [context], if any.
  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerClock>()?.animation;

  @override
  State<DsShimmerScope> createState() => _DsShimmerScopeState();
}

class _DsShimmerScopeState extends State<DsShimmerScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: DsMotion.durationLoop,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ShimmerClock(animation: _controller, child: widget.child);
}

class _ShimmerClock extends InheritedWidget {
  const _ShimmerClock({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_ShimmerClock oldWidget) =>
      oldWidget.animation != animation;
}
