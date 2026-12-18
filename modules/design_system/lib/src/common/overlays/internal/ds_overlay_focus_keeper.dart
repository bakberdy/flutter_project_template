import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Keeps keyboard focus in the overlay route it is in, so Escape keeps
/// closing it.
///
/// A browser drops focus to the page when the focused input goes away, for
/// example a field that is disabled while the dialog sends its request.
/// Flutter then parks the focus above the route, where no key reaches the
/// dialog. This takes it back while the route is the top one.
class DsOverlayFocusKeeper extends StatefulWidget {
  const DsOverlayFocusKeeper({required this.child, super.key});

  final Widget child;

  @override
  State<DsOverlayFocusKeeper> createState() => _DsOverlayFocusKeeperState();
}

class _DsOverlayFocusKeeperState extends State<DsOverlayFocusKeeper> {
  /// The route's focus scope.
  FocusScopeNode? _scope;
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = FocusScope.of(context, createDependency: false);
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocus);
    super.dispose();
  }

  bool get _parkedAbove {
    final scope = _scope;
    final focused = FocusManager.instance.primaryFocus;
    return scope != null &&
        (_route?.isCurrent ?? false) &&
        (focused == null || scope.ancestors.contains(focused));
  }

  void _onFocus() {
    if (!_parkedAbove) return;
    // After the change that parked it is applied.
    scheduleMicrotask(() {
      if (mounted && _parkedAbove) _scope?.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
