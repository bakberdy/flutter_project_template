import 'package:client_auth/client_auth.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';

/// Makes the sample data and the session tokens of the device agree after a
/// restart.
///
/// The signed-in person of the sample data is kept on the device
/// ([SampleWorld.restore]), like the tokens are. A session whose person is
/// gone (the app data was cleared, or the tokens outlived a reinstall) cannot
/// be served by the samples, so it ends here and the app starts signed out.
/// Nothing happens once the sign-in data source is your own: a real server
/// knows its sessions.
Future<void> restoreSampleSession(GetIt container) async {
  final world = container<SampleWorld>();
  await world.restore(container<LocalStorage>());
  if (container<AuthRemoteDataSource>() is! SampleDataSource) return;
  final tokens = container<TokenStorage>();
  if (world.current == null && await tokens.containsRefreshToken()) {
    await tokens.clearTokens();
  }
}
