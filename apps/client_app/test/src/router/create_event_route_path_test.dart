import 'package:client_app/src/session/pending_actions.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_events/client_events.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

void main() {
  group('event form path (Story 105.1, D2)', () {
    late PathNavigationHarness harness;

    setUp(() => harness = PathNavigationHarness());

    test('resolves to the event form with the place intact', () {
      final match = harness.match(
        ClientEventsPaths.createEvent(placeId: 'p-1'),
      );

      expect(match.name, EventEditorRoute.name);
      expect(match.queryParams.optString('placeId'), 'p-1');
    });

    test('the duplicate path carries the event it copies', () {
      final match = harness.match(ClientEventsPaths.duplicateEvent('e-7'));

      expect(match.name, EventEditorRoute.name);
      expect(match.queryParams.optString('duplicateOf'), 'e-7');
    });

    test('a signed-in user opens the form', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(
        ClientEventsPaths.createEvent(placeId: 'p-1'),
      );

      expect(opened, isTrue);
      expect(harness.written, isEmpty);
      expect(harness.signInPushed, isFalse);
    });

    test('a guest is sent to sign-in with the pending create_event, '
        'written first', () async {
      final opened = await harness.navigate(ClientEventsPaths.createEvent());

      expect(opened, isFalse);
      expect(harness.written, [
        const PendingAction(type: PendingAction.createEventType),
      ]);
      expect(harness.signInPushedAtWrite, [false]);
      expect(harness.signInPushed, isTrue);
    });

    test('the sign-in replaces a registration in progress', () async {
      harness.openRoutes.add(RegistrationRoute.name);

      await harness.navigate(ClientEventsPaths.createEvent());
      // The push of the guard reaches the guard again, as in the router.
      await harness.navigate(harness.pushedPaths.single);

      expect(harness.openRoutes, [AuthWrapperRoute.name]);
    });
  });

  group('pending actions of a guest', () {
    test('every action a guest can start has a handler', () {
      final actions = PendingActionRegistry();

      registerPendingActions(actions);

      for (final type in [
        PendingAction.createEventType,
        PendingAction.joinEventType,
        PendingAction.saveEventType,
        PendingAction.openChatType,
        PendingAction.joinPrivateLinkType,
      ]) {
        expect(actions.hasHandler(type), isTrue, reason: type);
      }
    });
  });
}
