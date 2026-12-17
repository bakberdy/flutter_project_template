import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// Screens opened by a guest follow the sign-in and the sign-out (BRQ-01 S2,
/// AC4).
const _en = Locale('en');

Finder _button(String label) => find.byWidgetPredicate(
  (widget) => widget is DsButton && widget.label == label,
  description: 'DsButton "$label"',
);

void main() {
  testWidgets('the event page opened as a guest offers the signed-in action '
      'after sign-in, also when the prompt is dismissed', (tester) async {
    final events = await ClientEventsLocalizations.delegate.load(_en);
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerSessionObjects,
      seed: (_) async => sl<FakeEventWorld>().seedEvent(),
    );
    await app.open(ClientEventsPaths.eventPageOf('e-1'));
    await tapVisible(tester, _button(events.eventActionJoin));
    await signInThroughTheApp(tester);
    // The resume prompt is dismissed.
    await tester.binding.handlePopRoute();
    await settleApp(tester);

    final reads = FakeCallControl.instance.calls(
      FakeParticipationRemoteDataSource.joinOp,
    );
    expect(reads, 0);
    await tapVisible(tester, _button(events.eventActionJoin));

    expect(
      FakeCallControl.instance.calls(FakeParticipationRemoteDataSource.joinOp),
      1,
      reason: 'the Join of a signed-in viewer joins',
    );
  });

  testWidgets('the feed shows the signed-in header after sign-in and the '
      'guest one after sign-out', (tester) async {
    final feed = await ClientFeedLocalizations.delegate.load(_en);
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerSessionObjects,
    );
    expect(find.text(feed.feedTitleGuest), findsOneWidget);
    expect(find.text(feed.feedChipAll), findsOneWidget);

    await app.open(ClientAuthPaths.signInWith());
    await signInThroughTheApp(tester);

    expect(app.shows('FeedTabRoute'), isTrue);
    expect(find.text(feed.feedTitleUser), findsOneWidget);
    expect(find.text(feed.feedChipForYou), findsOneWidget);
    expect(find.text(feed.feedTitleGuest), findsNothing);

    await signOutThroughTheApp(tester);

    expect(find.text(feed.feedTitleGuest), findsOneWidget);
    expect(find.text(feed.feedChipAll), findsOneWidget);
    expect(find.text(feed.feedTitleUser), findsNothing);
  });
}
