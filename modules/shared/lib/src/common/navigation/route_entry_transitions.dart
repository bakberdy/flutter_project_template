import 'package:flutter/widgets.dart';

/// Knows when a route is still running its entry transition, so the app can
/// hold pointer input until it is in place (`RouteEntryInputBlocker`).
///
/// A newly pushed route accepts pointers while it slides in, and so does its
/// modal barrier: the second tap of a double tap lands on whatever control of
/// the new page, sheet or dialog sits under the finger ("Log out" opens the
/// confirmation and its own "Log out" takes the second tap). Every navigator
/// of the app reports its pushes here through a [RouteEntryObserver]; the
/// blocker above the navigators asks [blocksInput] when a pointer goes down.
///
/// - A route counts while its animation runs forward. A route that is
///   already in place when it is pushed (no transition, a zero duration) is
///   never held. A route the platform shows without motion but whose
///   animation still runs (`DsPageTransitionsBuilder` under reduced
///   motion) is held for that time too, so double taps stay safe.
/// - Nothing is ever held for longer than twice the route's transition
///   duration, so a route whose animation cannot run (a tab that is not
///   shown mutes its tickers, a navigator that went away) never freezes the
///   app.
/// - Only pointers are held: semantics actions (a screen reader's double
///   tap) do not go through hit testing and stay available.
class RouteEntryTransitions {
  RouteEntryTransitions({Stopwatch Function()? stopwatch})
    : _stopwatch = stopwatch ?? (() => Stopwatch()..start());

  final Stopwatch Function() _stopwatch;

  /// The routes running their entry transition, with the time since their
  /// push.
  final Map<TransitionRoute<dynamic>, Stopwatch> _entering = {};

  /// Whether a route is still entering: pointer input waits.
  bool get blocksInput {
    _entering.removeWhere((route, since) => !_isEntering(route, since));
    return _entering.isNotEmpty;
  }

  static bool _isEntering(TransitionRoute<dynamic> route, Stopwatch since) =>
      route.isActive &&
      route.animation?.status == AnimationStatus.forward &&
      since.elapsed <= route.transitionDuration * 2;

  void _entered(Route<dynamic>? route) {
    if (route is! TransitionRoute<dynamic>) return;
    final since = _stopwatch();
    if (!_isEntering(route, since)) return;
    _entering[route] = since;
  }

  void _left(Route<dynamic>? route) => _entering.remove(route);
}

/// Reports the pushes of one navigator to a [RouteEntryTransitions]. An
/// observer serves a single navigator: the app's observer builder creates
/// one for each navigator, all over the same transitions.
class RouteEntryObserver extends NavigatorObserver {
  RouteEntryObserver(this._gate);

  final RouteEntryTransitions _gate;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _gate._entered(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _gate
      .._left(oldRoute)
      .._entered(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _gate._left(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _gate._left(route);
}
