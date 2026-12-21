import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The session objects live in the container (`registerSessionObjects`) over
/// the one current-user holder: the gate of the container, the gate of the
/// widget tree and the screens read the same user.
void main() {
  Future<ClientAppHandle> pump(WidgetTester tester, ClientViewer viewer) =>
      pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: viewer,
      );

  BuildContext treeContext() => find.byType(Navigator).evaluate().first;

  testWidgets('the container, the widget tree and the screens read one '
      'user and one pair of gates', (tester) async {
    await pump(tester, const ClientViewer.signedIn());
    final context = treeContext();

    expect(
      context.read<CurrentUserBloc>().state,
      sl<WatchCurrentUserUseCase>().current,
    );
    expect(
      context.read<PhoneVerificationGate>(),
      same(sl<PhoneVerificationGate>()),
    );
    expect(sl<WatchCurrentUserUseCase>().current.user?.id, isNotNull);
  });

  testWidgets('the phone gate asks an unverified phone for its code', (
    tester,
  ) async {
    final app = await pump(
      tester,
      const ClientViewer.signedIn(phoneVerified: false),
    );

    final answer = sl<PhoneVerificationGate>().ensureVerified();
    await app.settle();

    expect(app.rootStack, contains(PhoneVerificationWrapperRoute.name));
    app.router.back();
    await app.settle();
    expect(await answer, isFalse);
  });
}
