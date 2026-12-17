import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_events/client_events.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The organizer on the event page opens the organizer's profile for a user
/// and the registration wall for a guest (BRQ-02 S1 step 3, AC13; BRQ-03
/// A6). The seeded event is held by `u-9`, "Aida Nur".
Future<ClientAppHandle> _openEventPage(
  WidgetTester tester, {
  required ClientViewer viewer,
}) async {
  final app = await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerSessionObjects,
    viewer: viewer,
    seed: (_) async => sl<FakeEventWorld>().seedEvent(),
  );
  await app.open(ClientEventsPaths.eventPageOf('e-1'));
  expect(app.rootStack.last, EventPageRoute.name);
  return app;
}

Future<void> _tapOrganizer(WidgetTester tester) async {
  final l10n = await ClientEventsLocalizations.delegate.load(
    const Locale('en'),
  );
  await tapVisible(
    tester,
    find.text(l10n.eventPageOrganizerNameRole('Aida Nur')),
  );
  await settleApp(tester);
}

void main() {
  group('the organizer on the event page', () {
    testWidgets('a guest meets the registration wall, with no profile '
        'opened (AC13)', (tester) async {
      final app = await _openEventPage(tester, viewer: ClientViewer.guest);

      await _tapOrganizer(tester);

      expect(app.rootStack.last, ProfileWallRoute.name);
      expect(app.rootStack, isNot(contains(PublicProfileRoute.name)));
      expect(app.rootStack, contains(EventPageRoute.name));
    });

    testWidgets('a user opens the organizer profile', (tester) async {
      final app = await _openEventPage(
        tester,
        viewer: const ClientViewer.signedIn(),
      );

      await _tapOrganizer(tester);

      expect(app.rootStack.last, PublicProfileRoute.name);
      expect(app.rootStack, isNot(contains(ProfileWallRoute.name)));
      expect(app.rootStack, contains(EventPageRoute.name));
    });
  });
}
