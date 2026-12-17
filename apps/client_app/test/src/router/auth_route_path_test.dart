import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

void main() {
  late PathNavigationHarness harness;

  setUp(() => harness = PathNavigationHarness());

  group('sign-in path (BRQ-01 R18, AC22)', () {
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

    test('replaces a registration in progress (D6)', () async {
      harness.openRoutes.add(RegistrationRoute.name);
      await harness.navigate(ClientAuthPaths.signInWith());

      expect(harness.openRoutes, [AuthWrapperRoute.name]);
    });

    test('is refused for a signed-in user (D6)', () async {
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

    test('a later step is not a path of its own (R5)', () async {
      expect(await harness.navigate('${ClientAuthPaths.signIn}/code'), isFalse);
      expect(harness.openRoutes, isEmpty);
    });
  });

  group('sign-up path (BRQ-01 S2)', () {
    test('is the registration, a real route', () async {
      expect(
        harness.match(ClientAuthPaths.signUp).name,
        RegistrationRoute.name,
      );
      expect(await harness.navigate(ClientAuthPaths.signUp), isTrue);
      expect(harness.openRoutes, [RegistrationRoute.name]);
    });

    test('replaces a sign-in in progress', () async {
      harness.openRoutes.add(AuthWrapperRoute.name);

      await harness.navigate(ClientAuthPaths.signUp);

      expect(harness.openRoutes, [RegistrationRoute.name]);
    });

    test('a later step is not a path of its own (R5)', () async {
      for (final step in ['birth-date', 'stop', 'profile']) {
        expect(
          await harness.navigate('${ClientAuthPaths.signUp}/$step'),
          isFalse,
          reason: step,
        );
      }
      expect(harness.openRoutes, isEmpty);
    });
  });

  group('deletion notice path (BRQ-01 A19)', () {
    test('opens for a guest and closes sign-in and registration', () async {
      harness.openRoutes.addAll([
        AuthWrapperRoute.name,
        RegistrationRoute.name,
      ]);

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

  test(
    'two different flows asked for in one frame: only the first opens',
    () async {
      expect(await harness.navigate(ClientAuthPaths.signInWith()), isTrue);
      expect(await harness.navigate(ClientAuthPaths.signUp), isFalse);
      expect(harness.openRoutes, [AuthWrapperRoute.name]);

      await harness.endFrame();

      expect(await harness.navigate(ClientAuthPaths.signUp), isTrue);
      expect(harness.openRoutes, [RegistrationRoute.name]);
    },
  );

  group('the risk acknowledgment path', () {
    final path = ClientAuthPaths.riskAcknowledgmentFor('participant');

    test('passes for a signed-in user', () async {
      harness.signedIn = true;
      expect(await harness.navigate(path), isTrue, reason: path);
    });

    test('is refused for a guest, with no sign-in (BRQ-01 R1)', () async {
      expect(await harness.navigate(path), isFalse, reason: path);
      expect(harness.signInPushed, isFalse);
      expect(harness.written, isEmpty);
    });
  });
}
