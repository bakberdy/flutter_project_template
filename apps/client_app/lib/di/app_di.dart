import 'package:client_app/di/app_di.module.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

/// Registers the objects of the app itself (`AppApiModule`). The modules it
/// builds on are installed before it, by `configureDependencies`.
@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [AcceptLanguageHeadersProvider],
)
Future<void> configureAppDependencies() async =>
    ClientAppPackageModule().init(GetItHelper(GetIt.instance));
