// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_app/di/app_session_module.dart' as _i271;
import 'package:client_app/src/links/incoming_links.dart' as _i755;
import 'package:client_app/src/router/client_app_router.dart' as _i912;
import 'package:client_profile/client_profile.dart' as _i559;
import 'package:core/core.dart' as _i494;
import 'package:flutter/widgets.dart' as _i718;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientAppPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final appSessionModule = _$AppSessionModule();
    gh.lazySingleton<_i718.GlobalKey<_i811.PendingIntentListenerState>>(
      () => appSessionModule.pendingIntentListenerKey,
    );
    gh.lazySingleton<_i811.RouteEntryTransitions>(
      () => appSessionModule.routeEntryTransitions,
    );
    gh.lazySingleton<_i718.ValueNotifier<_i811.ClientMainTab?>>(
      () => appSessionModule.requestedTab,
      instanceName: 'requestedTab',
      dispose: _i271.disposeRequestedTab,
    );
    gh.lazySingleton<_i912.ClientAppRouter>(
      () => appSessionModule.router(
        gh<_i811.WatchCurrentUserUseCase>(),
        gh<_i559.WatchSessionPhaseUseCase>(),
        gh<_i811.SavePendingIntentUseCase>(),
      ),
      dispose: _i271.disposeRouter,
    );
    gh.lazySingleton<_i755.IncomingLinks>(
      () => appSessionModule.incomingLinks(
        gh<_i912.ClientAppRouter>(),
        gh<_i494.Talker>(),
      ),
    );
  }
}

class _$AppSessionModule extends _i271.AppSessionModule {}
