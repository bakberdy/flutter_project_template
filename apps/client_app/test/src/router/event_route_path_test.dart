import 'package:client_events/client_events.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

void main() {
  group('event page path (Story 103.2, D5)', () {
    late PathNavigationHarness harness;

    setUp(() => harness = PathNavigationHarness());

    test('resolves to the event page with the event id intact', () {
      final match = harness.match(ClientEventsPaths.eventPageOf('e-1'));

      expect(match.name, EventPageRoute.name);
      expect(match.params.getString('eventId'), 'e-1');
    });

    test('a uuid event id survives the path', () {
      const id = '7c9e6679-7425-40de-944b-e07fc1f90ae7';

      final match = harness.match(ClientEventsPaths.eventPageOf(id));

      expect(match.name, EventPageRoute.name);
      expect(match.params.getString('eventId'), id);
    });

    for (final signedIn in [false, true]) {
      test('opens for ${signedIn ? 'a user' : 'a guest'} with no sign-in '
          'check', () async {
        harness.signedIn = signedIn;

        final opened = await harness.navigate(
          ClientEventsPaths.eventPageOf('e-1'),
        );

        expect(opened, isTrue);
        expect(harness.written, isEmpty);
        expect(harness.signInPushed, isFalse);
        verifyNever(() => harness.stack.pushPath<Object?>(any()));
      });
    }
  });
}
