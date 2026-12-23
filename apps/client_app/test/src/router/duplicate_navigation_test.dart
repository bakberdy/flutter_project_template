// The route guard never stacks a page on itself: a second navigation to the
// route on top of the stack is refused, also when both come in the same turn
// (a double tap on a card opens one page).
import 'package:client_app/app/app.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';
import '../../support/register_app_objects.dart';

void main() {
  final documentD1 = ClientPreferencesPaths.legalDocumentOf(
    code: 'terms',
  );
  final documentD2 = ClientPreferencesPaths.legalDocumentOf(
    code: 'privacy',
  );

  test('the page on top is not opened again', () async {
    final harness = PathNavigationHarness(signedIn: true);

    expect(await harness.navigate(documentD1), isTrue);
    expect(await harness.navigate(documentD1), isFalse);

    // With the page gone, it opens again.
    harness.openRoutes.clear();
    expect(await harness.navigate(documentD1), isTrue);
  });

  test('another document, or the same one under another page, opens', () async {
    final harness = PathNavigationHarness(signedIn: true);

    expect(await harness.navigate(documentD1), isTrue);
    expect(await harness.navigate(documentD2), isTrue);
    expect(await harness.navigate(documentD1), isTrue);
  });

  group('two navigations in the same turn, on the router of the app', () {
    Future<ClientAppHandle> pump(WidgetTester tester, ClientViewer viewer) =>
        pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerAppObjects,
          viewer: viewer,
        );

    Future<void> openTogether(
      ClientAppHandle app,
      String first,
      String second,
    ) async {
      app.router.pushPath<Object?>(first).ignore();
      app.router.pushPath<Object?>(second).ignore();
      await app.settle();
    }

    testWidgets('the same page opens once, and one Back leaves it', (
      tester,
    ) async {
      final app = await pump(tester, const ClientViewer.signedIn());

      await openTogether(app, documentD1, documentD1);

      expect(app.rootStack, [
        RootNavigationRoute.name,
        LegalDocumentRoute.name,
      ]);
      await tester.binding.handlePopRoute();
      await app.settle();
      expect(app.rootStack, [RootNavigationRoute.name]);
    });

    testWidgets('two pages open both, in order', (tester) async {
      final app = await pump(tester, const ClientViewer.signedIn());

      await openTogether(app, documentD1, documentD2);

      expect(
        [for (final page in app.router.stack) page.routeData.match],
        [anything, contains('terms'), contains('privacy')],
      );
    });

    testWidgets('the sign-in flow opens once', (tester) async {
      final app = await pump(tester, ClientViewer.guest);

      await openTogether(
        app,
        ClientAuthPaths.signInWith(),
        ClientAuthPaths.signInWith(),
      );

      expect(app.rootStack, [RootNavigationRoute.name, AuthWrapperRoute.name]);
    });

    testWidgets('a guest meets one sign-in for a closed page', (tester) async {
      final app = await pump(tester, ClientViewer.guest);

      await openTogether(
        app,
        ClientNotificationsPaths.settings,
        ClientNotificationsPaths.settings,
      );

      expect(app.rootStack, [RootNavigationRoute.name, AuthWrapperRoute.name]);
      await tester.binding.handlePopRoute();
      await app.settle();
      expect(app.rootStack, [RootNavigationRoute.name]);
    });
  });
}
