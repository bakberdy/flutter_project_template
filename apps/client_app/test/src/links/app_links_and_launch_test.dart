import 'package:brand/brand.dart';
import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The platform hands the app a link while it runs (an app link or a
/// universal link of the operating system).
Future<void> _deliver(WidgetTester tester, String url) async {
  final message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', <String, dynamic>{'location': url}),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    message,
    (_) {},
  );
  await settleApp(tester);
}

/// One kind of link of the app (BRQ-12 S1, BRQ-03 A8, BRQ-07; spec 103-8) and
/// what it opens for a guest and for a signed-in user.
class _Link {
  const _Link(this.name, this.url, {required this.guest, required this.user});

  final String name;
  final String url;

  /// Route names of which one is on the active chain.
  final List<String> guest;
  final List<String> user;
}

/// The host of the brand's public web address.
final _host = Uri.parse(BrandConfig.webUrl).host;

final _links = <_Link>[
  const _Link(
    'a public event',
    '${BrandConfig.webUrl}/e/e-1',
    guest: ['EventPageRoute'],
    user: ['EventPageRoute'],
  ),
  _Link(
    'a public event on www',
    'https://www.$_host/e/e-1',
    guest: ['EventPageRoute'],
    user: ['EventPageRoute'],
  ),
  const _Link(
    'a public event with the Russian prefix and a trailing slash',
    '${BrandConfig.webUrl}/ru/e/e-1/',
    guest: ['EventPageRoute'],
    user: ['EventPageRoute'],
  ),
  const _Link(
    'a public event with the Kazakh prefix, a query and a fragment',
    '${BrandConfig.webUrl}/kk/e/e-1?utm=x#top',
    guest: ['EventPageRoute'],
    user: ['EventPageRoute'],
  ),
  const _Link(
    'a profile',
    '${BrandConfig.webUrl}/u/u-2',
    // BRQ-01 S11, AC20: the registration wall for a guest.
    guest: ['ProfileWallRoute'],
    user: ['PublicProfileRoute'],
  ),
  const _Link(
    'a private invitation',
    '${BrandConfig.webUrl}/i/tok-1',
    // BRQ-07: a guest sees the restricted view of the private event.
    guest: ['PrivateInviteRoute'],
    user: ['PrivateInviteRoute'],
  ),
];

/// Links the app does not claim: nothing opens, the app stays where it is
/// (spec 103-8, "unknown links").
final _ignored = <String>[
  'http://$_host/e/e-1',
  'https://example.com/e/e-1',
  '${BrandConfig.webUrl}/e/',
  '${BrandConfig.webUrl}/e/a/b',
  '${BrandConfig.webUrl}/ru/almaty',
  '${BrandConfig.webUrl}/e/ab%20cd',
  '${BrandConfig.webUrl}/',
  'custom-scheme://e/e-1',
];

void main() {
  group('a link while the app runs (BRQ-01 S8, S11; spec 103-8)', () {
    for (final link in _links) {
      testWidgets('${link.name}: opens for a guest', (tester) async {
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
        );

        await _deliver(tester, link.url);

        expect(link.guest.any(app.shows), isTrue, reason: '${app.routeChain}');
        // It opens over the Feed, which stays under it.
        expect(app.rootStack.first, 'RootNavigationRoute');
      });

      testWidgets('${link.name}: opens for a signed-in user', (tester) async {
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          viewer: const ClientViewer.signedIn(),
        );

        await _deliver(tester, link.url);

        expect(link.user.any(app.shows), isTrue, reason: '${app.routeChain}');
      });
    }

    for (final url in _ignored) {
      testWidgets('ignores $url', (tester) async {
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
        );

        await _deliver(tester, url);

        expect(app.routeChain, [
          'RootNavigationRoute',
          'MainNavigationRoute',
          'FeedTabRoute',
        ]);
        expect(app.rootStack, ['RootNavigationRoute']);
      });
    }

    testWidgets('a profile link for a guest: the wall keeps the profile as '
        'the pending destination', (tester) async {
      final l10n = await ClientProfileLocalizations.delegate.load(
        const Locale('en'),
      );
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      await _deliver(tester, '${BrandConfig.webUrl}/u/u-2');
      expect(app.shows('ProfileWallRoute'), isTrue);
      expect(find.text(l10n.otherProfileWallTitle), findsOneWidget);
      // No profile request is sent for a guest (BRQ-01 AC20).
      expect(
        FakeCallControl.instance.calls(FakePublicProfileRemoteDataSource.getOp),
        0,
      );
    });

    testWidgets(
      'a link for a restricted account does not leave the full-screen '
      'state',
      (tester) async {
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          viewer: const ClientViewer.suspended(reason: 'Spam'),
        );

        await _deliver(tester, '${BrandConfig.webUrl}/e/e-1');

        expect(app.routeChain, [
          'RootNavigationRoute',
          'AccountRestrictedRoute',
        ]);
      },
    );
  });

  group('a link of a cold start is held until the user is settled', () {
    testWidgets('a guest: the Feed starts, then the event opens', (
      tester,
    ) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        initialLink: '${BrandConfig.webUrl}/e/e-1',
      );

      expect(app.shows('EventPageRoute'), isTrue, reason: '${app.routeChain}');
      expect(app.rootStack.first, 'RootNavigationRoute');
    });

    testWidgets('a signed-in user: nothing opens while the user loads, then '
        'the event opens once', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
        initialLink: '${BrandConfig.webUrl}/e/e-1',
        seed: (_) async => FakeCallControl.instance.hold(
          FakeUserProfileRemoteDataSource.getCurrentUserOp,
        ),
      );

      expect(app.shows('EventPageRoute'), isFalse);

      FakeCallControl.instance.release(
        FakeUserProfileRemoteDataSource.getCurrentUserOp,
      );
      await settleApp(tester, seconds: 3);

      expect(app.shows('EventPageRoute'), isTrue, reason: '${app.routeChain}');
      expect(
        app.rootStack.where((name) => name == 'EventPageRoute'),
        hasLength(1),
        reason: 'a held link opens once',
      );
    });

    testWidgets('a profile link of a cold start for a guest shows the wall', (
      tester,
    ) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        initialLink: '${BrandConfig.webUrl}/u/u-2',
      );

      expect(
        app.shows('ProfileWallRoute'),
        isTrue,
        reason: '${app.routeChain}',
      );
    });

    testWidgets('an unknown link of a cold start starts the app normally', (
      tester,
    ) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        initialLink: '${BrandConfig.webUrl}/ru/almaty',
      );

      expect(app.routeChain, [
        'RootNavigationRoute',
        'MainNavigationRoute',
        'FeedTabRoute',
      ]);
    });
  });

  group('the guest onboarding (BRQ-01 S1 step 1; spec 103-1)', () {
    testWidgets('a guest sees it at the first launch; Skip returns to the '
        'Feed and it never comes back', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        onboarding: true,
      );
      expect(app.shows(OnboardingRoute.name), isTrue);

      final feed = await ClientFeedLocalizations.delegate.load(
        const Locale('en'),
      );
      await tapVisible(tester, find.text(feed.onboardingSkip));
      expect(app.shows(OnboardingRoute.name), isFalse);
      expect(app.shows('FeedTabRoute'), isTrue);
      final due = await tester.runAsync(
        () => sl<GuestChoicesStore>().isOnboardingDone(),
      );
      expect(due?.getOrElse(() => false), isTrue);
    });

    for (final viewer in [
      const ClientViewer.signedIn(),
      const ClientViewer.signedIn(phoneVerified: false),
      const ClientViewer.suspended(reason: 'Spam'),
    ]) {
      testWidgets('${viewer.label} never sees it', (tester) async {
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          viewer: viewer,
          onboarding: true,
        );

        expect(app.shows(OnboardingRoute.name), isFalse);
        expect(app.rootStack, ['RootNavigationRoute']);
      });
    }

    testWidgets('a guest who already finished it does not see it again', (
      tester,
    ) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      expect(app.shows(OnboardingRoute.name), isFalse);
    });
  });
}
