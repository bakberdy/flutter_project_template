import 'package:brand/brand.dart';
import 'package:client_app/app/app.dart';
import 'package:client_app/src/links/link_router.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/register_app_objects.dart';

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

/// A host of the brand's deep links.
final _host = BrandConfig.deepLinkHosts.first;

const _homeChain = [
  'RootNavigationRoute',
  'MainNavigationRoute',
  'HomeTabRoute',
];

/// The brand has no link patterns, so its links open nothing: the app stays
/// where it is.
final _ignored = <String>[
  'http://$_host/e/e-1',
  'https://example.com/e/e-1',
  'https://$_host/e/',
  'https://$_host/e/a/b',
  'https://$_host/ru/about',
  'https://$_host/e/ab%20cd',
  'https://$_host/',
  'https://$_host/e/e-1',
  'custom-scheme://e/e-1',
];

/// What a project adds: its links and the pages they open.
final _links = LinkRouter(
  hosts: {_host},
  patterns: [
    LinkPattern(
      name: 'legal documents',
      resolve: (segments) => segments.join('/') == 'legal'
          ? ClientPreferencesPaths.legalDocuments
          : null,
    ),
  ],
);

void main() {
  group('a link the app knows opens its page once', () {
    testWidgets('while the app runs', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: App(links: _links),
        registerApp: registerAppObjects,
      );

      await _deliver(tester, 'https://$_host/legal');

      expect(app.rootStack, ['RootNavigationRoute', LegalDocumentsRoute.name]);
    });

    testWidgets('when it starts the app', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: App(links: _links),
        registerApp: registerAppObjects,
        initialLink: 'https://$_host/legal',
      );

      expect(app.rootStack, ['RootNavigationRoute', LegalDocumentsRoute.name]);
    });
  });

  testWidgets('a link whose pattern fails opens nothing and is reported', (
    tester,
  ) async {
    final app = await pumpClientApp(
      tester,
      app: App(
        links: LinkRouter(
          hosts: {_host},
          patterns: [
            LinkPattern(name: 'broken', resolve: (_) => throw StateError('no')),
          ],
        ),
      ),
      registerApp: registerAppObjects,
    );

    // The log is off in tests.
    final talker = sl<Talker>()
      ..configure(settings: TalkerSettings(useConsoleLogs: false));

    await _deliver(tester, 'https://$_host/legal');

    expect(app.rootStack, ['RootNavigationRoute']);
    expect(
      talker.history.map((entry) => entry.message),
      contains('Link not opened'),
    );
  });

  group('a link while the app runs', () {
    for (final url in _ignored) {
      testWidgets('ignores $url', (tester) async {
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerAppObjects,
        );

        await _deliver(tester, url);

        expect(app.routeChain, _homeChain);
        expect(app.rootStack, ['RootNavigationRoute']);
      });
    }

    testWidgets('a link for a restricted account does not leave the '
        'full-screen state', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerAppObjects,
        viewer: const ClientViewer.suspended(reason: 'Spam'),
      );

      await _deliver(tester, 'https://$_host/e/e-1');

      expect(app.routeChain, [
        'RootNavigationRoute',
        'AccountRestrictedRoute',
      ]);
    });
  });

  group('a link of a cold start', () {
    testWidgets('an unknown link starts the app normally', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerAppObjects,
        initialLink: 'https://$_host/ru/about',
      );

      expect(app.routeChain, _homeChain);
    });

    testWidgets('a signed-in user starts on the home tab', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerAppObjects,
        viewer: const ClientViewer.signedIn(),
        initialLink: 'https://$_host/e/e-1',
      );

      expect(app.routeChain, _homeChain);
    });
  });
}
