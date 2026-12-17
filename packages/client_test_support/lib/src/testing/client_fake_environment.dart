import 'package:client_attendance/client_attendance.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_chats/client_chats.dart';
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:client_test_support/src/client_attendance/client_attendance_fakes.dart';
import 'package:client_test_support/src/client_auth/client_auth_fakes.dart';
import 'package:client_test_support/src/client_chats/client_chats_fakes.dart';
import 'package:client_test_support/src/client_events/event_organizer_fakes.dart';
import 'package:client_test_support/src/client_events/event_page_fakes.dart';
import 'package:client_test_support/src/client_feed/client_feed_fakes.dart';
import 'package:client_test_support/src/client_notifications/client_notifications_fakes.dart';
import 'package:client_test_support/src/client_plans/client_plans_fakes.dart';
import 'package:client_test_support/src/client_preferences/client_preferences_fakes.dart';
import 'package:client_test_support/src/client_profile/account_fakes.dart';
import 'package:client_test_support/src/client_profile/profile_fakes.dart';
import 'package:client_test_support/src/client_safety/client_safety_fakes.dart';
import 'package:client_test_support/src/shared/shared_fakes.dart';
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
/// The viewer is set through the same paths the app learns it from: the
/// token storage (a signed-in viewer has a refresh token, a guest none), the
/// fake `/v1/users/me` (`UserProfileRemoteDataSource`, read by the real
/// `UserBloc`), the fake risk-acknowledgment state and the real
/// `AccountRestrictionHolder`. Nothing is mocked.
class ClientFakeEnvironment {
  ClientFakeEnvironment._(this.session, this._offline);

  /// The viewer the fakes read; registered as `sl<ClientViewerSession>()`.
  final ClientViewerSession session;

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
  /// The Talker log of the app (requests, errors) is silent unless [logging]
  /// is true: turn it on to see what a screen asked of the data layer.
  static Future<ClientFakeEnvironment> create({
    ClientViewer viewer = ClientViewer.guest,
    bool logging = false,
  }) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await sl.reset();
    FakeCallControl.reset();
    // The mock stores are the in-memory plugin implementations tests use.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{});
    // The same: the in-memory secure store of the plugin.
    // ignore: invalid_use_of_visible_for_testing_member
    FlutterSecureStorage.setMockInitialValues(<String, String>{});

    final gh = FakeAwareGetItHelper(sl);
    await CorePackageModule().init(gh);

    if (!logging) sl<Talker>().disable();
    final offline = OfflineHttpClientAdapter();
    for (final name in const ['protectedApiClient', 'publicApiClient']) {
      sl<ApiClient>(instanceName: name).createGeneratedClient<void>(
        (dio) => dio.httpClientAdapter = offline,
      );
    }

    final session = ClientViewerSession(ClientViewer.guest);
    sl.registerSingleton<ClientViewerSession>(session);

    await registerClientAuthFakes(sl);
    await registerClientChatsFakes(sl);
    await registerClientAttendanceFakes(sl);
    await registerEventPageFakes(sl);
    await registerEventOrganizerFakes(sl);
    await registerProfileFakes(sl);
    await registerAccountFakes(sl);
    await registerClientPreferencesFakes(sl);
    await registerClientFeedFakes(sl);
    await registerClientNotificationsFakes(sl);
    await registerClientPlansFakes(sl);
    await registerClientSafetyFakes(sl);
    await registerSharedFakes(sl);

    // The order of `apps/client_app/lib/di/di.config.dart`.
    await ClientAuthPackageModule().init(gh);
    await ClientChatsPackageModule().init(gh);
    await ClientAttendancePackageModule().init(gh);
    await ClientEventsPackageModule().init(gh);
    await ClientProfilePackageModule().init(gh);
    await ClientPreferencesPackageModule().init(gh);
    await ClientFeedPackageModule().init(gh);
    await ClientNotificationsPackageModule().init(gh);
    await ClientPlansPackageModule().init(gh);
    await ClientSafetyPackageModule().init(gh);
    // What the app adds in `apps/client_app/lib/di`.
    registerGuestChoicesStore(sl);

    final environment = ClientFakeEnvironment._(session, offline);
    await environment.setViewer(viewer);
    return environment;
  }

  /// Makes [viewer] the viewer: writes or clears the session tokens, sets
  /// what the fake `/v1/users/me` and the fake risk-acknowledgment state
  /// answer, and the restriction details the app holds for a restricted
  /// account.
  ///
  /// A screen that is already pumped keeps the user it loaded; refresh it
  /// with `ClientTestRouter.refreshViewer`.
  Future<void> setViewer(ClientViewer viewer) async {
    session.viewer = viewer;
    final tokens = sl<TokenStorage>();
    final holder = sl<AccountRestrictionHolder>()..clear();
    if (!viewer.isSignedIn) {
      await tokens.clearTokens();
      return;
    }
    await tokens.saveAccessToken('fake-access-token');
    await tokens.saveRefreshToken('fake-refresh-token');
    if (viewer.isRestricted) {
      holder.hold(
        AccountRestriction(
          status: viewer.status == ClientAccountStatus.banned
              ? UserStatus.banned
              : UserStatus.suspended,
          reason: viewer.restrictionReason,
          blockedUntil: viewer.blockedUntil,
          appealCaseId: viewer.appealCaseId,
        ),
      );
    }
  }

  /// Forgets the calls and drops the container.
  Future<void> dispose() async {
    FakeCallControl.reset();
    await sl.reset();
  }
}
