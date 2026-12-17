import 'package:client_auth/client_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

void main() {
  group('risk acknowledgment path (Story 104.1)', () {
    late PathNavigationHarness harness;

    setUp(() => harness = PathNavigationHarness());

    for (final kind in AcknowledgmentKind.values) {
      test('${kind.name} resolves to the screen with the kind intact', () {
        final match = harness.match(
          ClientAuthPaths.riskAcknowledgmentFor(kind.name),
        );

        expect(match.name, RiskAcknowledgmentRoute.name);
        expect(match.params.getString('kind'), kind.name);
      });
    }

    test('passes the guard for a user', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(
        ClientAuthPaths.riskAcknowledgmentFor(
          AcknowledgmentKind.organizer.name,
        ),
      );

      expect(opened, isTrue);
      expect(harness.written, isEmpty);
      expect(harness.signInPushed, isFalse);
      verifyNever(() => harness.stack.pushPath<Object?>(any()));
    });

    test('is refused for a guest: only a signed-in user acknowledges '
        '(BRQ-01 R1)', () async {
      final opened = await harness.navigate(
        ClientAuthPaths.riskAcknowledgmentFor(
          AcknowledgmentKind.organizer.name,
        ),
      );

      expect(opened, isFalse);
      expect(harness.written, isEmpty);
      expect(harness.signInPushed, isFalse);
    });
  });
}
