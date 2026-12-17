import 'dart:async';

import 'package:client_auth/src/features/app_update/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Creates and closes the [MaintenanceBloc], provides it to [child] and
/// feeds it: a check after the first frame and on every return to the
/// foreground, and the service-unavailable signal of [apiClientFactory]
/// (Story 101.9, D4). The handler goes when the scope does.
class MaintenanceScope extends StatefulWidget {
  const MaintenanceScope({
    required this.apiClientFactory,
    required this.child,
    super.key,
  });

  final ApiClientFactory apiClientFactory;
  final Widget child;

  @override
  State<MaintenanceScope> createState() => _MaintenanceScopeState();
}

class _MaintenanceScopeState extends State<MaintenanceScope>
    with WidgetsBindingObserver {
  late final MaintenanceBloc _bloc = context.di<MaintenanceBloc>();

  void _onUnavailable() => _add(const MaintenanceEvent.serviceUnavailable());

  @override
  void initState() {
    super.initState();
    widget.apiClientFactory.registerServiceUnavailableHandler(_onUnavailable);
    WidgetsBinding.instance
      ..addObserver(this)
      ..addPostFrameCallback((_) {
        if (mounted) _add(const MaintenanceEvent.started());
      });
  }

  @override
  void dispose() {
    widget.apiClientFactory.unregisterServiceUnavailableHandler(_onUnavailable);
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_bloc.close());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _add(const MaintenanceEvent.resumed());
    }
  }

  /// A callback may arrive after the bloc was closed.
  void _add(MaintenanceEvent event) {
    if (!_bloc.isClosed) _bloc.add(event);
  }

  @override
  Widget build(BuildContext context) =>
      BlocProvider<MaintenanceBloc>.value(value: _bloc, child: widget.child);
}
