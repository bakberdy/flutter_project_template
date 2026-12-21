import 'package:client_app/di/app_di.module.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Registers the objects of the app itself (`AppSessionModule`). The modules
/// it builds on are installed before it, by `configureDependencies`.
@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [
    Talker,
    WatchCurrentUserUseCase,
    WatchSessionPhaseUseCase,
    SavePendingIntentUseCase,
  ],
)
Future<void> configureAppDependencies() async =>
    ClientAppPackageModule().init(GetItHelper(GetIt.instance));
