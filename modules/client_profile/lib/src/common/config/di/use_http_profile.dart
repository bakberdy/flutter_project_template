import 'package:client_profile/src/common/data/datasources/backend_user_reader.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/http_own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/repositories/own_profile_repository_impl.dart';
import 'package:client_profile/src/features/own_profile/domain/repositories/own_profile_repository.dart';
import 'package:client_profile/src/features/profile/data/datasources/http_user_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile/data/repositories/user_profile_repository_impl.dart';
import 'package:client_profile/src/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/http_profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/repositories/profile_editor_repository_impl.dart';
import 'package:client_profile/src/features/profile_editor/domain/repositories/profile_editor_repository.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';

/// Answers the current user, the own profile and the profile editor from the
/// server instead of the samples. Call it after the container is initialised
/// (`docs/connect-your-backend.md`).
///
/// The three data sources read `GET /auth/me` through the protected client of
/// `core` (base URL from `API_URL`) and save a name with `PUT /users/{id}`.
/// The repositories are singletons created at `init` over the samples, so
/// they are registered again over the HTTP data sources.
///
/// The rest of this module (photos, sessions, data export, account deletion)
/// stays on its samples.
Future<void> useHttpProfile(GetIt container) async {
  if (container.isRegistered<OwnProfileRemoteDataSource>()) {
    await container.unregister<OwnProfileRemoteDataSource>();
  }
  if (container.isRegistered<UserProfileRemoteDataSource>()) {
    await container.unregister<UserProfileRemoteDataSource>();
  }
  if (container.isRegistered<ProfileEditorRemoteDataSource>()) {
    await container.unregister<ProfileEditorRemoteDataSource>();
  }
  if (container.isRegistered<OwnProfileRepository>()) {
    await container.unregister<OwnProfileRepository>();
  }
  if (container.isRegistered<UserProfileRepository>()) {
    await container.unregister<UserProfileRepository>();
  }
  if (container.isRegistered<ProfileEditorRepository>()) {
    await container.unregister<ProfileEditorRepository>();
  }
  final client = container<ApiClient>(instanceName: 'protectedApiClient');
  final reader = BackendUserReader(client);
  container
    ..registerLazySingleton<OwnProfileRemoteDataSource>(
      () => HttpOwnProfileRemoteDataSource(reader),
    )
    ..registerLazySingleton<UserProfileRemoteDataSource>(
      () => HttpUserProfileRemoteDataSource(reader),
    )
    ..registerLazySingleton<ProfileEditorRemoteDataSource>(
      () => HttpProfileEditorRemoteDataSource(client, reader),
    )
    ..registerLazySingleton<OwnProfileRepository>(
      () => OwnProfileRepositoryImpl(container<OwnProfileRemoteDataSource>()),
    )
    ..registerLazySingleton<UserProfileRepository>(
      () => UserProfileRepositoryImpl(
        container<UserProfileRemoteDataSource>(),
        container<TokenStorage>(),
      ),
    )
    ..registerLazySingleton<ProfileEditorRepository>(
      () => ProfileEditorRepositoryImpl(
        container<ProfileEditorRemoteDataSource>(),
      ),
    );
}
