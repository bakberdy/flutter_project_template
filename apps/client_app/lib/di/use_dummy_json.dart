import 'package:client_app/di/dummy_json_api_error_interpreter.dart';
import 'package:client_app/di/dummy_json_session_refresher.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';

/// Whether `API_URL` points at a server. The template's placeholder and an
/// empty value both mean "no server": the app then runs on its samples.
bool get hasBackend {
  final url = Env.api.url.trim();
  return url.isNotEmpty && url != 'YOUR_API_URL';
}

/// Moves the app to the DummyJSON server (`API_URL`, for example
/// `https://dummyjson.com`): password sign-in, token refresh, the current
/// user, the own profile and the name editor are answered by it, and its
/// error answers are read by [DummyJsonApiErrorInterpreter].
///
/// Call it right after `sl.init()` and before anything resolves the API
/// client factory, which keeps the interpreter and the refresher it was built
/// with. Phone, Apple and Google sign-in, registration, notifications,
/// settings, photos, sessions, data export and account deletion stay on their
/// samples (see `appRemoteDataSources`), so a production build still needs
/// `ALLOW_SAMPLE_DATA` until those are replaced too.
Future<void> useDummyJson(GetIt container) async {
  await container.unregister<ApiErrorInterpreter>();
  await container.unregister<SessionRefresher>();
  container
    ..registerSingleton<ApiErrorInterpreter>(
      const DummyJsonApiErrorInterpreter(),
    )
    ..registerSingleton<SessionRefresher>(const DummyJsonSessionRefresher());
  await useHttpPasswordAuth(container);
  await useHttpProfile(container);
}
