import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

void main() {
  late PathNavigationHarness harness;

  setUp(() => harness = PathNavigationHarness());

  group('sign-in path', () {
    test('is the sign-in flow, a real route', () {
      expect(
        harness.match(ClientAuthPaths.signInWith()).name,
        AuthWrapperRoute.name,
      );
    });

    for (final mode in SignInMode.values) {
      test('${mode.name} opens the flow for a guest', () async {
        final opened = await harness.navigate(
          ClientAuthPaths.signInWith(mode: mode.name),
        );

        expect(opened, isTrue);
        expect(harness.openRoutes, [AuthWrapperRoute.name]);
        expect(harness.written, isEmpty);
      });
    }

    test('the mode travels in the path as a primitive', () {
      final match = harness.match(
        ClientAuthPaths.signInWith(mode: SignInMode.register.name),
      );

      expect(match.queryParams.optString('mode'), SignInMode.register.name);
    });

    test('is refused for a signed-in user', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(ClientAuthPaths.signInWith());

      expect(opened, isFalse);
      expect(harness.openRoutes, isEmpty);
    });

    test('opens again for a user whose session ended', () async {
      harness
        ..signedIn = true
        ..sessionEnded = true;

      expect(await harness.navigate(ClientAuthPaths.signInWith()), isTrue);
    });

    test('pushes nothing on the stack', () async {
      await harness.navigate(ClientAuthPaths.signInWith());

      verifyNever(() => harness.stack.pushPath<Object?>(any()));
    });
  });

  group('deletion notice path', () {
    test('opens for a guest and closes the sign-in', () async {
      harness.openRoutes.add(AuthWrapperRoute.name);

      final opened = await harness.navigate(
        ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
      );

      expect(opened, isTrue);
      expect(harness.openRoutes, [DeletionNoticeRoute.name]);
    });

    test('is refused for a signed-in user, who keeps the flows', () async {
      harness.signedIn = true;
      harness.openRoutes.add(AuthWrapperRoute.name);

      final opened = await harness.navigate(
        ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
      );

      expect(opened, isFalse);
      expect(harness.openRoutes, [AuthWrapperRoute.name]);
    });

    test('is a page of its own, not a gate', () {
      final match = harness.match(ClientProfilePaths.deletionNoticeDue());

      expect(match.name, DeletionNoticeRoute.name);
    });

    test('the due date travels in the path as a primitive', () {
      final match = harness.match(
        ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
      );

      expect(match.queryParams.optString('dueOn'), '2026-12-27');
    });
  });
}
