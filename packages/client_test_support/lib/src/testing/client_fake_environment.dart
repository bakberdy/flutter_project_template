import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/src/client_auth/client_auth_fakes.dart';
import 'package:client_test_support/src/client_notifications/client_notifications_fakes.dart';
import 'package:client_test_support/src/client_preferences/client_preferences_fakes.dart';
import 'package:client_test_support/src/client_profile/account_fakes.dart';
import 'package:client_test_support/src/client_profile/profile_fakes.dart';
import 'package:client_test_support/src/core/sample/sample_api_error_interpreter.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:client_test_support/src/core/sample/sample_session_refresher.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:client_test_support/src/testing/breakable_storage_values.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:client_test_support/src/testing/offline_http_client_adapter.dart';
import 'package:core/core.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every client module started on the real container of the app (the same
/// order as `apps/client_app/lib/di`), with the real blocs, use cases and
/// repositories, and fakes in place of the remote data sources:
///
/// - core is the real one; its platform services run on the in-memory
///   mocks of the plugins (`SharedPreferences.setMockInitialValues`,
///   `FlutterSecureStorage.setMockInitialValues`), so tokens and local
///   stores work and start empty;
/// - the Dio of both `ApiClient`s (`protectedApiClient`, `publicApiClient`)
///   has an adapter that fails at once with a connection error: a data
///   source that has no fake yet answers with an offline failure instead of
///   hanging (see [apiRequestsWithoutFake]);
/// - the fakes of the modules are registered first (`registerClient...`),
///   then each module starts around them (see `FakeAwareGetItHelper`).
///
/// The viewer is set through the same paths the app learns it from: the token
/// storage (a signed-in viewer has a refresh token, a guest none) and the
/// sample account (`SampleAccountState`, read by the real current-user use
/// cases). The details of a restriction are in neither: `pumpClientRoutes` and
/// `pumpClientApp` report them as the API layer does. Nothing is mocked.
class ClientFakeEnvironment {
  ClientFakeEnvironment._(this.session, this.secureStorage, this._offline);

  /// The viewer the fakes read; registered as `sl<ClientViewerSession>()`.
  final ClientViewerSession session;

  /// What the secure storage of the device holds. Set `broken` to make every
  /// call of it fail.
  final BreakableStorageValues secureStorage;

  final OfflineHttpClientAdapter _offline;

  /// The viewer now.
  ClientViewer get viewer => session.viewer;

  /// The `METHOD path` of every API request that reached the network layer
  /// because no fake answered it. A test of a screen expects it to be empty.
  List<String> get apiRequestsWithoutFake => List.unmodifiable(_offline.paths);

  /// Starts everything in the global container [sl] and makes [viewer] the
  /// viewer. Resets the container and [FakeCallControl] first, so call it in
  /// every test (or `setUp`) and `dispose` in `tearDown`.
  ///
  /// The realm is a fake one and the browser is
  /// `sl<FakeBrowserAuthorizationDataSource>`: a successful try makes the
  /// viewer signed in.
  ///
  /// The Talker log of the app (requests, errors) is silent unless [logging]
  /// is true: turn it on to see what a screen asked of the data layer.
  static Future<ClientFakeEnvironment> create({
    ClientViewer viewer = ClientViewer.guest,
    bool logging = false,
  }) async {
    final environment = await _start(logging: logging);
    await environment.setViewer(viewer);
    return environment;
  }

  /// The app was closed and starts again on the same device: a new container
  /// on what this run saved. The servers still know the viewer, and nobody
  /// touches the tokens, so the app itself decides who is signed in.
  Future<ClientFakeEnvironment> restart() => _start(previous: this);

  static Future<ClientFakeEnvironment> _start({
    bool logging = false,
    ClientFakeEnvironment? previous,
  }) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await sl.reset();
    FakeCallControl.reset();
    if (previous == null) {
      // The mock stores are the in-memory plugin implementations tests use.
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues(<String, Object>{});
    } else {
      // The new run reads what was saved, not what the last one remembers.
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.resetStatic();
    }
    final secureStorage = previous?.secureStorage ?? BreakableStorageValues();
    // The same: the in-memory secure store of the plugin.
    // ignore: invalid_use_of_visible_for_testing_member
    FlutterSecureStorage.setMockInitialValues(secureStorage);

    // What the app supplies to core: the samples stand in for a backend.
    sl
      ..registerSingleton<SampleWorld>(SampleWorld())
      ..registerSingleton<ApiErrorInterpreter>(
        const SampleApiErrorInterpreter(),
      )
      ..registerSingleton<SessionRefresher>(SampleSessionRefresher());

    final gh = FakeAwareGetItHelper(sl);
    await CorePackageModule().init(gh);

    sl<Talker>().settings.enabled = logging;
    final offline = OfflineHttpClientAdapter();
    for (final name in const ['protectedApiClient', 'publicApiClient']) {
      sl<ApiClient>(instanceName: name).dio.httpClientAdapter = offline;
    }

    final session = ClientViewerSession(previous?.viewer ?? ClientViewer.guest);
    sl.registerSingleton<ClientViewerSession>(session);

    await registerClientAuthFakes(sl);
    await registerProfileFakes(sl);
    await registerAccountFakes(sl);
    await registerClientPreferencesFakes(sl);
    await registerClientNotificationsFakes(sl);
    _registerKeycloak(session);

    // The order of `apps/client_app/lib/di/di.config.dart`.
    await SharedPackageModule().init(gh);
    await ClientAuthPackageModule().init(gh);
    await ClientProfilePackageModule().init(gh);
    await ClientPreferencesPackageModule().init(gh);
    await ClientNotificationsPackageModule().init(gh);

    return ClientFakeEnvironment._(session, secureStorage, offline);
  }

  static void _registerKeycloak(ClientViewerSession session) {
    final browser = FakeBrowserAuthorizationDataSource(
      onSignedIn: () => session.viewer = const ClientViewer.signedIn(),
    );
    sl
      ..registerSingleton<KeycloakConfig>(
        KeycloakConfig(
          issuer: 'https://id.example.com/realms/app',
          clientId: 'mobile-app',
          bundleId: 'com.example.app',
          isDevelopment: false,
        ),
      )
      ..registerSingleton<FakeBrowserAuthorizationDataSource>(browser)
      ..registerSingleton<BrowserAuthorizationDataSource>(browser);
  }

  /// Makes [viewer] the viewer: writes or clears the session tokens and makes
  /// the sample account follow it.
  ///
  /// A screen that is already pumped keeps the user it loaded; refresh it
  /// with `ClientTestRouter.refreshViewer`.
  Future<void> setViewer(ClientViewer viewer) async {
    session.viewer = viewer;
    if (sl.isRegistered<SampleCalls>()) {
      final behavior = sl<SampleCalls>();
      if (behavior is TestSampleCalls) behavior.forgetViewer();
    }
    final tokens = sl<TokenStorage>();
    if (!viewer.isSignedIn) {
      await tokens.clearTokens();
      return;
    }
    await tokens.saveAccessToken('fake-access-token');
    await tokens.saveRefreshToken('fake-refresh-token');
  }

  /// Forgets the calls and drops the container.
  Future<void> dispose() async {
    FakeCallControl.reset();
    await sl.reset();
  }
}
