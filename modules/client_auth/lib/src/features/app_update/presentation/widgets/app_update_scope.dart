import 'dart:async';

import 'package:client_auth/src/features/app_update/presentation/blocs/app_update/app_update_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Creates and closes the [AppUpdateBloc], provides it to [child] and asks
/// for the app-update check once after the first frame and each time the app
/// returns to the foreground (Story 101.8, D2, D6); the use case reuses an
/// answer younger than 5 minutes.
class AppUpdateScope extends StatefulWidget {
  const AppUpdateScope({required this.child, super.key});

  final Widget child;

  @override
  State<AppUpdateScope> createState() => _AppUpdateScopeState();
}

class _AppUpdateScopeState extends State<AppUpdateScope>
    with WidgetsBindingObserver {
  late final AppUpdateBloc _bloc = context.di<AppUpdateBloc>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
      ..addObserver(this)
      ..addPostFrameCallback((_) {
        if (mounted) _add(const AppUpdateEvent.started());
      });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_bloc.close());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _add(const AppUpdateEvent.resumed());
    }
  }

  /// A callback may arrive after the bloc was closed (the app is being
  /// torn down); adding to a closed bloc throws.
  void _add(AppUpdateEvent event) {
    if (!_bloc.isClosed) _bloc.add(event);
  }

  @override
  Widget build(BuildContext context) =>
      BlocProvider<AppUpdateBloc>.value(value: _bloc, child: widget.child);
}
