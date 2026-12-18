import 'package:client_auth/client_auth.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';

/// THE WORKED EXAMPLE of "Connect your backend": answers the app
/// configuration (the update gate and the maintenance notice) from your
/// server instead of the sample.
///
/// It replaces the registration of [AppConfigRemoteDataSource] with the HTTP
/// one, built on the public client of `core` (base URL from
/// `config/env/client/config.<flavor>.json`, key `API_URL`). Call it from
/// `configureDependencies` after `sl.init()` to switch it on:
///
/// ```dart
/// await useHttpAppConfig(sl);
/// ```
///
/// `docs/connect-your-backend.md` shows the steps, and what is left to do for
/// the other data sources.
Future<void> useHttpAppConfig(GetIt container) async {
  if (container.isRegistered<AppConfigRemoteDataSource>()) {
    await container.unregister<AppConfigRemoteDataSource>();
  }
  container.registerLazySingleton<AppConfigRemoteDataSource>(
    () => HttpAppConfigRemoteDataSource(
      container<ApiClient>(instanceName: 'publicApiClient'),
    ),
  );
}
