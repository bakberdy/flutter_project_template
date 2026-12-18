import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The legal documents from every place that offers them, on the real app with
/// its real router and guard.
const _link = 'Documents and rules';
const _signInLink = 'Legal documents';
const _type = 'terms_of_service';

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settleApp(tester);
}

/// Opens a document from the list and goes back to where the list was opened.
Future<void> _readAndReturn(WidgetTester tester, ClientAppHandle app) async {
  expect(app.rootStack.last, LegalDocumentsRoute.name);
  await tester.tap(
    find.text(FakePublishedLegalDocumentsRemoteDataSource.titleOf(_type, 'en')),
  );
  await app.settle();
  expect(app.rootStack.last, LegalDocumentRoute.name);
  expect(
    find.text(
      FakePublishedLegalDocumentsRemoteDataSource.bodyOf(_type, '1.0', 'en'),
    ),
    findsOneWidget,
  );
  await _back(tester);
  expect(app.rootStack.last, LegalDocumentsRoute.name);
  await _back(tester);
}

void main() {
  Future<ClientAppHandle> pump(WidgetTester tester, ClientViewer viewer) =>
      pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: viewer,
      );

  testWidgets('a guest reads them from the registration wall', (tester) async {
    final app = await pump(tester, ClientViewer.guest);
    await tapMainTab(tester, 'Profile');
    await app.settle();

    // The link ends the wall, which scrolls under the floating navigation.
    final wall = find.descendant(
      of: find.byType(GuestWall),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(wall).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    await tapClearOfDock(tester, find.widgetWithText(DsLink, _link));
    await app.settle();
    await _readAndReturn(tester, app);

    expect(find.byType(GuestWall), findsOneWidget);
    expect(app.rootStack, isNot(contains(AuthWrapperRoute.name)));
  });

  testWidgets('a guest reads them from the sign-in and stays in it', (
    tester,
  ) async {
    final app = await pump(tester, ClientViewer.guest);
    await app.open(ClientAuthPaths.signIn);

    // The debug dock floats over the link, so the link is pressed through
    // its callback, which is what the tap would call.
    tester
        .widget<DsLink>(find.widgetWithText(DsLink, _signInLink))
        .onPressed
        ?.call();
    await app.settle();
    expect(app.rootStack, contains(AuthWrapperRoute.name));
    await _readAndReturn(tester, app);

    expect(app.rootStack.last, AuthWrapperRoute.name);
    expect(find.byType(DsPhoneField), findsOneWidget);
  });

  testWidgets('a user opens them above the app', (tester) async {
    final app = await pump(tester, const ClientViewer.signedIn());
    await app.open(ClientPreferencesPaths.legalDocuments);

    await _readAndReturn(tester, app);

    expect(app.rootStack, hasLength(1));
  });
}
