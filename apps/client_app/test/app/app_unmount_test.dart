import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/core/sample/sample_api_error_interpreter.dart';
import 'package:client_test_support/src/core/sample/sample_session_refresher.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The `ApiClientFactory` of the app that remembers which handlers are still
/// registered on it.
class _RecordingFactory extends ApiClientFactory {
  _RecordingFactory({required super.tokenStorage, required super.talker})
    : super(
        refresher: SampleSessionRefresher(),
        errors: const SampleApiErrorInterpreter(),
      );

  final Set<Object> live = {};

  @override
  void registerSessionEndHandler(
    Future<void> Function(SessionEndReason reason) handler,
  ) {
    live.add(handler);
    super.registerSessionEndHandler(handler);
  }

  @override
  void unregisterSessionEndHandler(
    Future<void> Function(SessionEndReason reason) handler,
  ) {
    live.remove(handler);
    super.unregisterSessionEndHandler(handler);
  }

  @override
  void registerAccountStateHandler(
    Future<void> Function(AccountStateReport report) handler,
  ) {
    live.add(handler);
    super.registerAccountStateHandler(handler);
  }

  @override
  void unregisterAccountStateHandler(
    Future<void> Function(AccountStateReport report) handler,
  ) {
    live.remove(handler);
    super.unregisterAccountStateHandler(handler);
  }

  @override
  void registerServiceUnavailableHandler(void Function() handler) {
    live.add(handler);
    super.registerServiceUnavailableHandler(handler);
  }

  @override
  void unregisterServiceUnavailableHandler(void Function() handler) {
    live.remove(handler);
    super.unregisterServiceUnavailableHandler(handler);
  }
}

/// The app goes away: its scopes dispose their coordinators before the current
/// user's holder and the router close, so nothing is left running, registered
/// or thrown, whatever the app was doing.
void main() {
  late _RecordingFactory factory;

  Future<ClientAppHandle> pump(
    WidgetTester tester, {
    ClientViewer viewer = const ClientViewer.signedIn(),
    bool holdUser = false,
    bool recording = true,
  }) => pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerSessionObjects,
    viewer: viewer,
    seed: (_) async {
      if (recording) {
        factory = _RecordingFactory(
          tokenStorage: sl<TokenStorage>(),
          talker: sl<Talker>(),
        );
        await sl.unregister<ApiClientFactory>();
        sl.registerSingleton<ApiClientFactory>(factory);
      }
      if (holdUser) {
        FakeCallControl.instance.hold(
          SampleUserProfileRemoteDataSource.getCurrentUserOp,
        );
      }
    },
  );

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  }

  void expectNothingLeft(WidgetTester tester, {bool handlers = true}) {
    expect(tester.takeException(), isNull);
    if (handlers) {
      expect(factory.live, isEmpty, reason: 'no handler left on the factory');
    }
    expect(sl<ClientAppRouter>().navigatorKey.currentContext, isNull);
  }

  testWidgets('the app registers its handlers and removes them', (
    tester,
  ) async {
    await pump(tester);
    expect(factory.live, isNotEmpty);

    await unmount(tester);

    expectNothingLeft(tester);
  });

  testWidgets('a guest app goes away with nothing left', (tester) async {
    await pump(tester, viewer: ClientViewer.guest);

    await unmount(tester);

    expectNothingLeft(tester);
  });

  testWidgets('it goes away while the user loads', (tester) async {
    await pump(tester, holdUser: true);
    expect(sl<WatchCurrentUserUseCase>().current.status.isLoading, isTrue);

    await unmount(tester);
    // The answer arrives after the app went away.
    FakeCallControl.instance.release(
      SampleUserProfileRemoteDataSource.getCurrentUserOp,
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(seconds: 30));

    expectNothingLeft(tester);
  });

  testWidgets('it goes away during a re-sign-in', (tester) async {
    final l10n = await ClientAppLocalizations.delegate.load(
      const Locale('en'),
    );
    // The session end comes from the real factory the clients report to.
    final app = await pump(tester, recording: false);
    await endSessionThroughTheApp(tester);
    await tapAlertAction(tester, l10n.sessionExpiredSignIn);
    await settleApp(tester);
    expect(app.shows(AuthWrapperRoute.name), isTrue);

    await unmount(tester);

    expectNothingLeft(tester, handlers: false);
  });

  testWidgets('it goes away while the expired dialog is open', (tester) async {
    final l10n = await ClientAppLocalizations.delegate.load(
      const Locale('en'),
    );
    await pump(tester, recording: false);
    await endSessionThroughTheApp(tester);
    expect(find.text(l10n.sessionExpiredTitle), findsOneWidget);

    await unmount(tester);

    expectNothingLeft(tester, handlers: false);
  });
}
