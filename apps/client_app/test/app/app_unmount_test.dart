import 'package:auto_route/auto_route.dart' show RootStackRouter;
import 'package:client_app/app/app.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/register_app_objects.dart';

/// The app goes away: its scopes close their Blocs, their subscriptions and the
/// router, so nothing is left running, registered or thrown, whatever the app
/// was doing.
void main() {
  /// Interceptors of both clients: who listens to their reports is one more.
  int interceptors() => [
    for (final name in const ['protectedApiClient', 'publicApiClient'])
      sl<ApiClient>(instanceName: name).dio.interceptors.length,
  ].fold(0, (sum, length) => sum + length);

  late int before;
  late RootStackRouter router;

  Future<ClientAppHandle> pump(
    WidgetTester tester, {
    ClientViewer viewer = const ClientViewer.signedIn(),
    bool holdUser = false,
  }) async {
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerAppObjects,
      viewer: viewer,
      seed: (_) async {
        before = interceptors();
        if (holdUser) {
          FakeCallControl.instance.hold(
            SampleUserRemoteDataSource.getCurrentUserOp,
          );
        }
      },
    );
    router = app.router;
    return app;
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  }

  void expectNothingLeft(WidgetTester tester) {
    expect(tester.takeException(), isNull);
    expect(interceptors(), before, reason: 'nobody listens to the clients');
    expect(router.navigatorKey.currentContext, isNull);
  }

  testWidgets('the app registers its handlers and removes them', (
    tester,
  ) async {
    await pump(tester);
    expect(interceptors(), before + 3);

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
    final context = find.byType(Navigator).evaluate().first;
    expect(context.read<UserBloc>().state.status.isLoading, isTrue);

    await unmount(tester);
    // The answer arrives after the app went away.
    FakeCallControl.instance.release(
      SampleUserRemoteDataSource.getCurrentUserOp,
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(seconds: 30));

    expectNothingLeft(tester);
  });

  testWidgets('it goes away during a re-sign-in', (tester) async {
    final l10n = await ClientProfileLocalizations.delegate.load(
      const Locale('en'),
    );
    final app = await pump(tester);
    await endSessionThroughTheApp(tester);
    await tapAlertAction(tester, l10n.sessionExpiredSignIn);
    await settleApp(tester);
    expect(app.shows(AuthWrapperRoute.name), isTrue);

    await unmount(tester);

    expectNothingLeft(tester);
  });

  testWidgets('it goes away while the expired dialog is open', (tester) async {
    final l10n = await ClientProfileLocalizations.delegate.load(
      const Locale('en'),
    );
    await pump(tester);
    await endSessionThroughTheApp(tester);
    expect(find.text(l10n.sessionExpiredTitle), findsOneWidget);

    await unmount(tester);

    expectNothingLeft(tester);
  });
}
