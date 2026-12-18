import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:material_ui/material_ui.dart';

/// The page transition of the design-system theme for one [platform]
/// (`ThemeData.pageTransitionsTheme`).
///
/// Delegates to the transition Material uses on [platform]
/// ([platformBuilder]), so its gestures stay (the iOS edge swipe, Android
/// predictive back), and times routes with the motion tokens:
/// [DsMotion.durationEnter] forwards and [DsMotion.durationExit]
/// back.
///
/// When the platform asks for reduced motion (`context.dsReduceMotion`)
/// the platform builder still wraps the page — gestures keep working — but
/// receives a completed animation for the page and a dismissed one for the
/// page above it, so nothing moves: the new page is in place at once and
/// the previous page stays still. The route keeps its token durations (a
/// builder's duration cannot read the platform setting); only the motion
/// is removed.
@immutable
class DsPageTransitionsBuilder extends PageTransitionsBuilder {
  const DsPageTransitionsBuilder({required this.platform});

  final TargetPlatform platform;

  /// The transition Material uses on [platform].
  PageTransitionsBuilder get platformBuilder =>
      const PageTransitionsTheme().builders[platform] ??
      const ZoomPageTransitionsBuilder();

  @override
  Duration get transitionDuration => DsMotion.durationEnter;

  @override
  Duration get reverseTransitionDuration => DsMotion.durationExit;

  @override
  DelegatedTransitionBuilder? get delegatedTransition {
    final delegated = platformBuilder.delegatedTransition;
    if (delegated == null) return null;
    return (context, animation, secondaryAnimation, allowSnapshotting, child) =>
        context.dsReduceMotion
        ? child
        : delegated(
            context,
            animation,
            secondaryAnimation,
            allowSnapshotting,
            child,
          );
  }

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduce = context.dsReduceMotion;
    return platformBuilder.buildTransitions(
      route,
      context,
      reduce ? kAlwaysCompleteAnimation : animation,
      reduce ? kAlwaysDismissedAnimation : secondaryAnimation,
      child,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DsPageTransitionsBuilder && other.platform == platform;

  @override
  int get hashCode => platform.hashCode;
}
