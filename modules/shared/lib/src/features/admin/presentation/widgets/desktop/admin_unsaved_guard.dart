import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/admin/domain/contracts/admin_unsaved_changes.dart';

/// Keeps the unsaved input of the form below it (BRQ-13 R16): Back, the
/// scrim and Escape ask first while [isDirty], and the shell knows about the
/// form for section switches, in-app navigation and the browser. It works on
/// a screen and inside a dialog, whose Cancel and close controls go through
/// `Navigator.maybePop` to be asked about too.
///
/// [isDirty] is read when something tries to leave, so it needs no rebuild
/// to stay current. It answers false once the input is saved.
class AdminUnsavedGuard extends StatefulWidget {
  const AdminUnsavedGuard({
    required this.isDirty,
    required this.child,
    super.key,
  });

  final bool Function() isDirty;
  final Widget child;

  /// Leaves the dialog of [context] from its own Cancel or close control,
  /// which asks first while its form holds unsaved input.
  static void leave(BuildContext context) => Navigator.of(context).maybePop();

  @override
  State<AdminUnsavedGuard> createState() => _AdminUnsavedGuardState();
}

class _AdminUnsavedGuardState extends State<AdminUnsavedGuard>
    implements AdminUnsavedForm, PopEntry<Object?> {
  AdminUnsavedChanges? _unsaved;
  ModalRoute<Object?>? _route;
  RouteData<dynamic>? _routeData;
  ValueListenable<TickerModeData>? _ticker;

  /// False in a section that is not the one open.
  bool _inOpenSection = true;
  late final _LazyCanPop _canPop = _LazyCanPop(() => !isDirty);

  /// The staff member chose to lose the input, which is on its way out.
  bool _discarded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final unsaved = context.read<AdminUnsavedChanges?>();
    if (unsaved != _unsaved) {
      _unsaved?.unregister(this);
      _unsaved = unsaved?..register(this);
    }
    _ticker = TickerMode.getValuesNotifier(context);
    _inOpenSection = Visibility.of(context);
    _routeData = context
        .getInheritedWidgetOfExactType<RouteDataScope>()
        ?.routeData;
    final route = ModalRoute.of(context);
    if (route != _route) {
      _route?.unregisterPopEntry(this);
      _route = route;
      // Without a registry there is nobody to ask, so nothing is held back.
      if (_unsaved != null) route?.registerPopEntry(this);
    }
  }

  @override
  void dispose() {
    _route?.unregisterPopEntry(this);
    _unsaved?.unregister(this);
    _canPop.dispose();
    super.dispose();
  }

  @override
  bool get isDirty =>
      mounted &&
      !_discarded &&
      // A dialog on its way out after a save has nothing left to lose.
      (_route?.isActive ?? true) &&
      widget.isDirty();

  @override
  bool get isVisible =>
      mounted &&
      _inOpenSection &&
      (_ticker?.value.enabled ?? true) &&
      (_route?.isCurrent ?? true);

  @override
  String? get location {
    final segments = <String>[];
    for (var data = _routeData; data != null; data = data.parent) {
      segments.insertAll(
        0,
        data.match.split('/').where((segment) => segment.isNotEmpty),
      );
    }
    return _routeData == null ? null : '/${segments.join('/')}';
  }

  @override
  ValueListenable<bool> get canPopNotifier => _canPop;

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (!didPop && isDirty) unawaited(_askAndLeave(result));
  }

  @override
  @Deprecated('Required by PopEntry; the result variant is the one in use.')
  void onPopInvoked(bool didPop) => onPopInvokedWithResult(didPop, null);

  Future<void> _askAndLeave(Object? result) async {
    final unsaved = _unsaved;
    if (unsaved == null || !await unsaved.confirm(AdminLeaveKind.discard)) {
      return;
    }
    if (!mounted) return;
    _discarded = true;
    if (_routeData case final data?) {
      // Through the router, so a first screen of its stack still goes back.
      await data.router.maybePop(result);
    } else {
      Navigator.of(context).pop(result);
    }
    // The screen could not be left: the input is still unsaved.
    if (mounted && (_route?.isCurrent ?? false)) _discarded = false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// "May be left" computed when asked, so it follows the fields without a
/// rebuild of the guard.
class _LazyCanPop extends ChangeNotifier implements ValueListenable<bool> {
  _LazyCanPop(this._compute);

  final bool Function() _compute;

  @override
  bool get value => _compute();
}
