import 'dart:async';

import 'package:client_app/app/app.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_restriction.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/current_user/data/datasources/user_local_data_source.dart';
import 'package:shared/src/features/current_user/data/repositories/user_repository_impl.dart';

import '../../support/register_app_objects.dart';

const _loadUser = SampleUserRemoteDataSource.getCurrentUserOp;

final _savedUser = User(
  id: 'user-1',
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

class _MockSessionRefresher extends Mock implements SessionRefresher {}

/// The tokens of [_tokens], which cannot be deleted.
class _KeptTokenStorage extends Fake implements TokenStorage {
  _KeptTokenStorage(this._tokens);

  final TokenStorage _tokens;

  @override
  Future<String?> getRefreshToken() => _tokens.getRefreshToken();

  @override
  Future<bool> containsRefreshToken() => _tokens.containsRefreshToken();

  @override
  Future<void> clearTokens() async => throw PlatformException(code: 'storage');
}

BuildContext _context() => find.byType(Navigator).evaluate().first;

CurrentUserState _user() => _context().read<UserBloc>().state;

/// The server refuses every renewal of the session: the account is deleted on
/// [dueOn].
Future<void> _refuseRenewals(DateTime dueOn) async {
  final refresher = _MockSessionRefresher();
  registerFallbackValue(
    sl<ApiClient>(instanceName: 'protectedApiClient').dio,
  );
  when(
    () => refresher.refresh(
      dio: any(named: 'dio'),
      refreshToken: any(named: 'refreshToken'),
    ),
  ).thenThrow(
    fakeClientApiError(
      path: '/session/refresh',
      statusCode: 403,
      errorCode: 'ACCOUNT_DELETION_PENDING',
      deletionDueOn: dueOn,
    ),
  );
  await sl.unregister<ApiClient>(instanceName: 'protectedApiClient');
  sl.registerSingleton<ApiClient>(
    ApiClientFactory(
      tokenStorage: sl<TokenStorage>(),
      talker: sl<Talker>(),
      refresher: refresher,
      sessionLock: sl<Lock>(),
      errors: sl<ApiErrorInterpreter>(),
      headersProviders: () => const [],
    ).createProtected(config: ApiConfig(baseUrl: Env.api.url)),
    instanceName: 'protectedApiClient',
  );
}

void main() {
  Future<ClientAppHandle> pump(
    WidgetTester tester, {
    ClientViewer viewer = const ClientViewer.signedIn(),
    User? savedUser,
    FutureOr<void> Function()? seed,
  }) => pumpClientApp(
    tester,
    app: App(savedUser: savedUser),
    registerApp: registerAppObjects,
    viewer: viewer,
    seed: (_) async => seed?.call(),
  );

  testWidgets('the screens and the route guard read one user', (tester) async {
    final app = await pump(tester);
    expect(_user().user?.id, 'user-1');

    await app.open(ClientNotificationsPaths.settings);
    expect(app.rootStack.last, NotificationSettingsRoute.name);
    await tester.binding.handlePopRoute();
    await app.settle();

    await signOutThroughTheApp(tester);
    expect(_user().user, isNull);

    await app.open(ClientNotificationsPaths.settings);
    expect(app.rootStack.last, AuthWrapperRoute.name);
  });

  group('the user saved on the device', () {
    testWidgets('shows the shell at once, while the user still loads', (
      tester,
    ) async {
      final app = await pump(
        tester,
        savedUser: _savedUser,
        seed: () => FakeCallControl.instance.hold(_loadUser),
      );

      expect(_user().status.isLoading, isTrue);
      expect(app.shows(MainNavigationRoute.name), isTrue);
      await app.open(ClientNotificationsPaths.settings);
      expect(app.rootStack.last, NotificationSettingsRoute.name);

      FakeCallControl.instance.release(_loadUser);
      await app.settle();
      expect(_user().status.isSuccess, isTrue);
    });

    testWidgets('without one the splash waits for the load', (tester) async {
      final app = await pump(
        tester,
        seed: () => FakeCallControl.instance.hold(_loadUser),
      );

      expect(app.shows(MainNavigationRoute.name), isFalse);
      expect(app.shows(SplashRoute.name), isTrue);

      FakeCallControl.instance.release(_loadUser);
      await app.settle();
      expect(app.shows(MainNavigationRoute.name), isTrue);
    });
  });

  testWidgets('a log-out that cannot clear the device keeps the person signed '
      'in', (tester) async {
    final errors = <Object>[];
    // The app reports what nothing in it catches.
    await runZonedGuarded(() => pump(tester), (error, _) => errors.add(error));
    final tokens = sl<TokenStorage>();
    await sl.unregister<UserRepository>();
    sl.registerSingleton<UserRepository>(
      UserRepositoryImpl(
        sl<UserRemoteDataSource>(),
        sl<UserLocalDataSource>(),
        _KeptTokenStorage(tokens),
        sl<Lock>(),
      ),
    );
    await sl.resetLazySingleton<LogOutUseCase>();

    await signOutThroughTheApp(tester);

    expect(errors, [isA<PlatformException>()]);
    expect(_user().user?.id, 'user-1');
    expect(await tester.runAsync(tokens.containsRefreshToken), isTrue);
  });

  group('what the API layer reports', () {
    testWidgets("a guest's 401 shows nothing and starts no load", (
      tester,
    ) async {
      final l10n = await ClientProfileLocalizations.delegate.load(
        const Locale('en'),
      );
      final app = await pump(tester, viewer: ClientViewer.guest);
      final before = _user();

      await endSessionThroughTheApp(tester);

      expect(_user(), before);
      expect(find.text(l10n.sessionExpiredTitle), findsNothing);
      expect(app.rootStack, [RootNavigationRoute.name]);
    });

    testWidgets('a restriction reported while the user loads shows with its '
        'details', (tester) async {
      final l10n = await ClientProfileLocalizations.delegate.load(
        const Locale('en'),
      );
      final until = DateTime.now().add(const Duration(days: 20));
      final viewer = ClientViewer.suspended(blockedUntil: until);
      final app = await pump(tester);
      await app.environment.setViewer(viewer);
      FakeCallControl.instance.hold(_loadUser);
      _context().read<UserBloc>().add(const UserEvent.refreshRequested());
      await tester.pump();
      expect(_user().status.isLoading, isTrue);

      await reportRestrictionThroughTheApp(tester, viewer);
      await tester.pump();
      FakeCallControl.instance.release(_loadUser);
      await app.settle();

      expect(app.shows(AccountRestrictedRoute.name), isTrue);
      expect(
        find.text(l10n.accountRestrictedUntil(until.toLocal())),
        findsOneWidget,
      );
    });

    testWidgets('a renewal refused for a pending deletion opens the notice '
        'over the guest Home', (tester) async {
      final l10n = await ClientProfileLocalizations.delegate.load(
        const Locale('en'),
      );
      final dueOn = DateTime.utc(2027, 1, 15);
      final app = await pump(tester, seed: () => _refuseRenewals(dueOn));

      await endSessionThroughTheApp(tester);

      expect(_user().user, isNull);
      expect(app.rootStack, [
        RootNavigationRoute.name,
        DeletionNoticeRoute.name,
      ]);
      expect(find.text(l10n.userDeletionRequestedDueOn(dueOn)), findsOneWidget);
      expect(find.text(l10n.sessionExpiredTitle), findsNothing);
      expect(
        await tester.runAsync(() => sl<TokenStorage>().containsRefreshToken()),
        isFalse,
      );
    });
  });

  group('the reported restriction is forgotten when', () {
    Future<ClientAppHandle> pumpRestricted(WidgetTester tester) async {
      final app = await pump(
        tester,
        viewer: const ClientViewer.suspended(reason: 'Spam'),
      );
      expect(_user().restriction?.reason, 'Spam');
      return app;
    }

    testWidgets('the session ends', (tester) async {
      await pumpRestricted(tester);

      await endSessionThroughTheApp(tester);

      expect(_user().restriction, isNull);
    });

    testWidgets('the account deletion is requested', (tester) async {
      final app = await pumpRestricted(tester);

      _context().read<NavigationBloc>().add(
        NavigationEvent.accountDeletionRequested(DateTime.utc(2027, 1, 15)),
      );
      await app.settle();

      expect(_user().restriction, isNull);
    });

    testWidgets('somebody signs in', (tester) async {
      final app = await pumpRestricted(tester);

      _context().read<NavigationBloc>().add(
        const NavigationEvent.authenticated(),
      );
      await app.settle();

      expect(_user().restriction, isNull);
    });
  });

  group('a link', () {
    /// What `App` sends for a link it knows, and for a tapped push.
    void open(String path) => _context().read<NavigationBloc>().add(
      NavigationEvent.linkOpened(path),
    );

    testWidgets('waits until the user is known, then opens once', (
      tester,
    ) async {
      final app = await pump(
        tester,
        seed: () => FakeCallControl.instance.hold(_loadUser),
      );
      open(ClientNotificationsPaths.settings);
      await app.settle();
      expect(app.rootStack, [RootNavigationRoute.name]);

      FakeCallControl.instance.release(_loadUser);
      await app.settle();

      expect(app.rootStack, [
        RootNavigationRoute.name,
        NotificationSettingsRoute.name,
      ]);
    });

    testWidgets('waits five seconds at most', (tester) async {
      final app = await pump(
        tester,
        seed: () => FakeCallControl.instance.hold(_loadUser),
      );
      open(ClientPreferencesPaths.legalDocuments);
      // Four seconds after the start, then six.
      await app.settle();
      expect(app.rootStack, [RootNavigationRoute.name]);
      await app.settle();

      expect(app.rootStack.last, LegalDocumentsRoute.name);
      expect(_user().status.isLoading, isTrue);
      FakeCallControl.instance.release(_loadUser);
      await app.settle();
    });

    testWidgets('opens at once while the app runs', (tester) async {
      final app = await pump(tester);

      open(ClientNotificationsPaths.settings);
      await app.settle();

      expect(app.rootStack.last, NotificationSettingsRoute.name);
    });

    testWidgets('the push whose tap started the app opens its page', (
      tester,
    ) async {
      final app = await pump(
        tester,
        seed: () {
          FakeCallControl.instance.hold(_loadUser);
          sl<FakePushRepository>().launchWith(
            const NotificationTarget(
              type: NotificationTarget.notificationSettings,
            ),
          );
        },
      );
      expect(app.rootStack, [RootNavigationRoute.name]);

      FakeCallControl.instance.release(_loadUser);
      await app.settle();

      expect(app.rootStack.last, NotificationSettingsRoute.name);
    });
  });
}
