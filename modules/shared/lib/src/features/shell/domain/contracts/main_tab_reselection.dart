import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// Tells the tab roots of the main navigation that the active tab was
/// tapped again (BRQ-01 R18: re-tap scrolls the tab to its top).
///
/// The shell creates it, provides it with [MainTabReselectionScope] and
/// calls [reselect]; a tab root reacts through [MainTabScrollToTop].
class MainTabReselection extends ChangeNotifier {
  /// The active tab was tapped again.
  void reselect() => notifyListeners();

  /// The reselection of the enclosing shell; null outside a shell.
  static MainTabReselection? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<MainTabReselectionScope>()
      ?.reselection;
}

/// Provides the shell's [MainTabReselection] to its tabs.
class MainTabReselectionScope extends InheritedWidget {
  const MainTabReselectionScope({
    required this.reselection,
    required super.child,
    super.key,
  });

  final MainTabReselection reselection;

  @override
  bool updateShouldNotify(MainTabReselectionScope oldWidget) =>
      reselection != oldWidget.reselection;
}

/// Enables tickers only while the tab route around it is the active tab
/// of the enclosing `AutoTabsRouter`, so [MainTabScrollToTop] and
/// animations in the kept-alive inactive tabs stay still. Wraps the root
/// screen of a main tab.
class MainTabTickerMode extends StatelessWidget {
  const MainTabTickerMode({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tabs = context.watchTabsRouter;
    final active = tabs.currentChild?.name == context.routeData.name;
    return TickerMode(enabled: active, child: child);
  }
}

/// Scrolls [controller] to its top when the shell reports a reselection,
/// but only in the active tab ([TickerMode] enabled) and while its route
/// is the current one (no screen pushed over the tab root). Without a
/// shell or without attached scroll views it does nothing.
class MainTabScrollToTop extends StatefulWidget {
  const MainTabScrollToTop({
    required this.controller,
    required this.child,
    super.key,
  });

  final ScrollController controller;
  final Widget child;

  @override
  State<MainTabScrollToTop> createState() => _MainTabScrollToTopState();
}

class _MainTabScrollToTopState extends State<MainTabScrollToTop> {
  MainTabReselection? _reselection;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reselection = MainTabReselection.maybeOf(context);
    if (reselection == _reselection) return;
    _reselection?.removeListener(_onReselected);
    _reselection = reselection?..addListener(_onReselected);
  }

  @override
  void dispose() {
    _reselection?.removeListener(_onReselected);
    super.dispose();
  }

  void _onReselected() {
    if (!mounted || !TickerMode.valuesOf(context).enabled) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final controller = widget.controller;
    if (!controller.hasClients) return;
    for (final position in controller.positions) {
      // Each attached view goes back to its start.
      position.animateTo(
        position.minScrollExtent,
        duration: DsMotion.durationMedium,
        curve: DsMotion.easingStandard,
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
