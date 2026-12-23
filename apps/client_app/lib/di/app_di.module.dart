// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_app/di/app_api_module.dart' as _i627;
import 'package:client_preferences/client_preferences.dart' as _i344;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;

class ClientAppPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final appApiModule = _$AppApiModule();
    gh.lazySingleton<List<_i494.ApiRequestHeadersProvider>>(
      () => appApiModule.requestHeadersProviders(
        gh<_i344.AcceptLanguageHeadersProvider>(),
      ),
    );
  }
}

class _$AppApiModule extends _i627.AppApiModule {}
