import 'package:client_auth/src/features/auth/data/datasources/http_password_auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/password_auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/repositories/password_auth_repository_impl.dart';
import 'package:client_auth/src/features/auth/domain/repositories/password_auth_repository.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';

/// Signs in with a username and a password against the server instead of the
/// sample: [PasswordAuthRemoteDataSource] becomes
/// [HttpPasswordAuthRemoteDataSource], built on the public client of `core`
/// (base URL from `config/env/client/config.<flavor>.json`, key `API_URL`).
///
/// Call it from `configureDependencies` after `sl.init()`:
///
/// ```dart
/// await useHttpPasswordAuth(sl);
/// ```
///
/// The repository is a singleton created at `init` with the sample, so it is
/// registered again here with the HTTP data source. Phone, Apple and Google
/// sign-in are not touched.
Future<void> useHttpPasswordAuth(GetIt container) async {
  if (container.isRegistered<PasswordAuthRepository>()) {
    await container.unregister<PasswordAuthRepository>();
  }
  if (container.isRegistered<PasswordAuthRemoteDataSource>()) {
    await container.unregister<PasswordAuthRemoteDataSource>();
  }
  container
    ..registerLazySingleton<PasswordAuthRemoteDataSource>(
      () => HttpPasswordAuthRemoteDataSource(
        container<ApiClient>(instanceName: 'publicApiClient'),
      ),
    )
    ..registerLazySingleton<PasswordAuthRepository>(
      () => PasswordAuthRepositoryImpl(
        container<PasswordAuthRemoteDataSource>(),
        container<TokenStorage>(),
        container<DeviceInfoService>(),
      ),
    );
}
