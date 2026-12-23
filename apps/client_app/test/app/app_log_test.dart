import 'package:client_app/app/app.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/register_app_objects.dart';

void main() {
  testWidgets('the route log names the pages and holds none of their '
      'arguments', (tester) async {
    const reason = 'Spam in chats';
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerAppObjects,
      viewer: const ClientViewer.suspended(reason: reason),
      // The log is off in tests.
      seed: (_) async => sl<Talker>().configure(
        settings: TalkerSettings(useConsoleLogs: false),
      ),
    );

    final page = app.router.topRoute;
    expect(page.name, 'AccountRestrictedRoute');
    expect('${page.route.args}', contains('AccountRestriction'));

    final entries = sl<Talker>().history.where(
      (entry) => entry.key == TalkerKey.route,
    );
    expect(
      entries.map((entry) => entry.message),
      contains('Opened AccountRestrictedRoute'),
    );
    expect(
      entries.map((entry) => entry.generateTextMessage()).join('\n'),
      allOf(isNot(contains('AccountRestriction(')), isNot(contains(reason))),
    );
  });

  testWidgets('a build without a log does not offer to open it', (
    tester,
  ) async {
    final l10n = await SharedLocalizations.delegate.load(const Locale('en'));
    await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerAppObjects,
    );

    expect(Env.logging.enabled, isFalse);
    // The other developer tools stay.
    expect(find.byType(Banner), findsOneWidget);
    expect(find.text(l10n.debugTalkerOpen), findsNothing);
  });
}
