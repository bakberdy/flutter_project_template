import 'package:client_app/app/app.dart';
import 'package:client_app/di/app_session_module.dart';
import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/register_app_objects.dart';

/// The session objects live in the container (`AppSessionModule`) over
/// the one current-user holder: the gate of the container, the gate of the
/// widget tree and the screens read the same user.
void main() {
  Future<ClientAppHandle> pump(WidgetTester tester, ClientViewer viewer) =>
      pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerAppObjects,
        viewer: viewer,
      );

  BuildContext treeContext() => find.byType(Navigator).evaluate().first;

  testWidgets('the container, the widget tree and the screens read one '
      'user and the guard', (tester) async {
    await pump(tester, const ClientViewer.signedIn());
    final context = treeContext();

    expect(
      context.read<UserBloc>().state,
      sl<WatchCurrentUserUseCase>().current,
    );
    expect(sl<WatchCurrentUserUseCase>().current.user?.id, isNotNull);
  });

  testWidgets('the module registers the router, the links, the transitions, '
      'the requested tab and the listener key once each', (tester) async {
    await pump(tester, ClientViewer.guest);

    expect(sl<ClientAppRouter>(), same(sl<ClientAppRouter>()));
    expect(sl<IncomingLinks>(), same(sl<IncomingLinks>()));
    expect(sl<RouteEntryTransitions>(), same(sl<RouteEntryTransitions>()));
    expect(
      sl<ValueNotifier<ClientMainTab?>>(instanceName: requestedTabName).value,
      isNull,
    );
    expect(
      sl<GlobalKey<PendingIntentListenerState>>(),
      same(sl<GlobalKey<PendingIntentListenerState>>()),
    );
  });
}
