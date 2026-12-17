import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

void main() {
  group('public profile path (Story 102.2, D2)', () {
    late PathNavigationHarness harness;

    setUp(() => harness = PathNavigationHarness());

    test('resolves to the public profile with the user id intact', () {
      final match = harness.match(ClientProfilePaths.publicProfileOf('u-2'));

      expect(match.name, PublicProfileRoute.name);
      expect(match.params.getString('userId'), 'u-2');
    });

    test(
      'a signed-in viewer opens the public profile and drops the wall',
      () async {
        harness.signedIn = true;

        final opened = await harness.navigate(
          ClientProfilePaths.publicProfileOf('u-2'),
        );

        expect(opened, isTrue);
        verifyNever(() => harness.stack.pushPath<Object?>(any()));
        final predicate =
            verify(() => harness.stack.removeWhere(captureAny()))
                    .captured
                    .single
                as RouteDataPredicate;
        final wall = MockRouteData();
        when(() => wall.name).thenReturn(ProfileWallRoute.name);
        final other = MockRouteData();
        when(() => other.name).thenReturn(PublicProfileRoute.name);
        expect(predicate(wall), isTrue);
        expect(predicate(other), isFalse);
      },
    );

    test("the viewer's own id opens the same public view", () async {
      harness.signedIn = true;

      final opened = await harness.navigate(
        ClientProfilePaths.publicProfileOf('me'),
      );

      expect(opened, isTrue);
      verifyNever(() => harness.stack.pushPath<Object?>(any()));
    });

    test('a guest meets the registration wall, not the profile', () async {
      final opened = await harness.navigate(
        ClientProfilePaths.publicProfileOf('u-2'),
      );

      expect(opened, isFalse);
      verify(
        () => harness.stack.pushPath<Object?>(
          ClientProfilePaths.profileWallOf('u-2'),
        ),
      ).called(1);
      verifyNever(() => harness.stack.removeWhere(any()));
    });

    test('the decision is taken on every open, not once', () async {
      harness.signedIn = true;
      expect(
        await harness.navigate(ClientProfilePaths.publicProfileOf('a')),
        isTrue,
      );
      harness.signedIn = false;
      expect(
        await harness.navigate(ClientProfilePaths.publicProfileOf('b')),
        isFalse,
      );
      harness.signedIn = true;
      expect(
        await harness.navigate(ClientProfilePaths.publicProfileOf('c')),
        isTrue,
      );

      verify(
        () => harness.stack.pushPath<Object?>(
          ClientProfilePaths.profileWallOf('b'),
        ),
      ).called(1);
      verifyNever(
        () => harness.stack.pushPath<Object?>(
          ClientProfilePaths.profileWallOf('a'),
        ),
      );
    });

    test('the wall path resolves with the user id intact', () {
      final match = harness.match(ClientProfilePaths.profileWallOf('u-9'));

      expect(match.name, ProfileWallRoute.name);
      expect(match.params.getString('userId'), 'u-9');
    });
  });

  group('request path (BRQ-01 A18; Story 102.10)', () {
    late PathNavigationHarness harness;

    setUp(() => harness = PathNavigationHarness());

    test('resolves to the request with the id intact', () {
      final match = harness.match(ClientProfilePaths.requestDetailOf('r-1'));

      expect(match.name, RequestDetailRoute.name);
      expect(match.params.getString('requestId'), 'r-1');
    });

    test('a user opens the request and drops the wall', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(
        ClientProfilePaths.requestDetailOf('r-1'),
      );

      expect(opened, isTrue);
      verifyNever(() => harness.stack.pushPath<Object?>(any()));
      final predicate =
          verify(() => harness.stack.removeWhere(captureAny())).captured.single
              as RouteDataPredicate;
      final wall = MockRouteData();
      when(() => wall.name).thenReturn(RequestWallRoute.name);
      expect(predicate(wall), isTrue);
    });

    test('a guest meets the wall of the request', () async {
      final opened = await harness.navigate(
        ClientProfilePaths.requestDetailOf('r-2'),
      );

      expect(opened, isFalse);
      verify(
        () => harness.stack.pushPath<Object?>(
          ClientProfilePaths.requestWallOf('r-2'),
        ),
      ).called(1);
    });

    test('the wall path resolves with the request id intact', () {
      final match = harness.match(ClientProfilePaths.requestWallOf('r-2'));

      expect(match.name, RequestWallRoute.name);
      expect(match.params.getString('requestId'), 'r-2');
    });

    test('a signed-in user opens my requests and the data export', () async {
      harness.signedIn = true;
      for (final path in [
        ClientProfilePaths.myRequests,
        ClientProfilePaths.dataExport,
      ]) {
        expect(await harness.navigate(path), isTrue, reason: path);
      }
    });

    test('a guest is signed in first, resuming on the Profile tab '
        '(BRQ-01 R1, S11)', () async {
      for (final path in [
        ClientProfilePaths.myRequests,
        ClientProfilePaths.dataExport,
        ClientProfilePaths.deleteAccount,
      ]) {
        expect(await harness.navigate(path), isFalse, reason: path);
      }
      expect(
        harness.written,
        everyElement(
          const PendingDestination.tab(ClientMainTab.profile),
        ),
      );
      expect(harness.written, hasLength(3));
      expect(harness.signInPushed, isTrue);
    });
  });
}
