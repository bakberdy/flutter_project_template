// The legal documents (BRQ-14 S2, A3, A4, AC5) on the real screens, blocs,
// use cases and repository; only the server is a fake.
import 'package:client_preferences/client_preferences.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/helpers/legal_document_format.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';

const _list = FakePublishedLegalDocumentsRemoteDataSource.listCurrentOp;
const _get = FakePublishedLegalDocumentsRemoteDataSource.getOp;
const _type = 'privacy_policy';

String _title([String type = _type, String language = 'en']) =>
    FakePublishedLegalDocumentsRemoteDataSource.titleOf(type, language);
String _body(String version, [String language = 'en']) =>
    FakePublishedLegalDocumentsRemoteDataSource.bodyOf(
      _type,
      version,
      language,
    );
String _summary(String version, [String language = 'en']) =>
    FakePublishedLegalDocumentsRemoteDataSource.summaryOf(
      _type,
      version,
      language,
    );

FakePublishedLegalDocumentsRemoteDataSource get _server =>
    sl<FakePublishedLegalDocumentsRemoteDataSource>();

final _documentPath = ClientPreferencesPaths.legalDocumentOf(
  documentType: _type,
  documentId: FakePublishedLegalDocumentsRemoteDataSource.idOf(
    _type,
    '1.0',
    'en',
  ),
);

Future<void> _start([ClientViewer viewer = ClientViewer.guest]) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
}

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  String path = ClientPreferencesPaths.legalDocuments,
  Locale locale = const Locale('en'),
  Size size = const Size(360, 1400),
}) => pumpClientRoutes(
  tester,
  routes: clientPreferencesLegalRoutes,
  path: path,
  locale: locale,
  size: size,
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settleClient(tester);
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settleClient(tester);
}

void main() {
  for (final (name, viewer) in [
    ('a guest', ClientViewer.guest),
    ('a user', const ClientViewer.signedIn()),
  ]) {
    testWidgets('$name sees every document and opens one', (tester) async {
      await _start(viewer);
      final shell = await _pump(tester);

      for (final type in FakePublishedLegalDocumentsRemoteDataSource.types) {
        expect(find.text(_title(type)), findsOneWidget);
      }
      expect(
        find.text('Version 1.0 · from December 1, 2026'),
        findsNWidgets(
          FakePublishedLegalDocumentsRemoteDataSource.types.length,
        ),
      );

      await _tap(tester, find.text(_title()));

      expect(shell.authWallRequested, isFalse);
      expect(find.text(_summary('1.0')), findsOneWidget);
      expect(
        find.text('Version 1.0 · effective from December 1, 2026'),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.text(_summary('1.0'))).dy,
        lessThan(tester.getTopLeft(find.text(_body('1.0'))).dy),
        reason: 'the short summary comes first',
      );
    });
  }

  testWidgets('Russian shows the date as in the design', (tester) async {
    await _start();
    await _pump(tester, locale: const Locale('ru'));

    expect(find.text('Версия 1.0 · с 1 декабря 2026'), findsWidgets);
  });

  testWidgets('another language of the same version opens in place', (
    tester,
  ) async {
    await _start();
    await _pump(tester, path: _documentPath);
    expect(find.byType(DsFilterChip), findsNWidgets(3));

    await _tap(tester, find.text('Қазақша'));

    expect(find.text(_body('1.0', 'kk')), findsOneWidget);
    expect(find.text(_body('1.0')), findsNothing);
  });

  testWidgets('the Russian interface offers Russian and Kazakh', (
    tester,
  ) async {
    await _start();
    await _pump(
      tester,
      path: ClientPreferencesPaths.legalDocumentOf(
        documentType: _type,
        documentId: FakePublishedLegalDocumentsRemoteDataSource.idOf(
          _type,
          '1.0',
          'ru',
        ),
      ),
      locale: const Locale('ru'),
    );

    expect(
      tester
          .widgetList<DsFilterChip>(find.byType(DsFilterChip))
          .map((chip) => (chip.label, chip.selected)),
      [('Русский', true), ('Қазақша', false)],
    );
  });

  testWidgets('a language that cannot be loaded keeps the text shown', (
    tester,
  ) async {
    await _start();
    await _pump(tester, path: _documentPath);
    FakeCallControl.instance
      ..hold(_get)
      ..failNextOffline(_get);

    await tester.tap(find.text('Қазақша'));
    await tester.pump();
    expect(find.text(_body('1.0')), findsNothing);
    expect(find.byType(DsSkeleton), findsOneWidget);

    FakeCallControl.instance.release(_get);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(_body('1.0')), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    await settleClient(tester);
  });

  testWidgets('offline: the downloaded documents stay readable (A4)', (
    tester,
  ) async {
    await _start();
    await _pump(tester);
    await _tap(tester, find.text(_title()));
    await _back(tester);
    _server.publish(_type, version: '1.1');
    FakeCallControl.instance
      ..failNextOffline(_list)
      ..failNextOffline(_get);

    await _tap(tester, find.text(_title()));

    expect(find.text('No network'), findsOneWidget);
    expect(find.text('Saved version 1.0 is shown.'), findsOneWidget);
    expect(find.text(_body('1.0')), findsOneWidget);
  });

  testWidgets('offline: the downloaded list is shown again (A4)', (
    tester,
  ) async {
    await _start();
    await _pump(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    FakeCallControl.instance.failNextOffline(_list);
    await _pump(tester);

    expect(find.text('The saved list is shown.'), findsOneWidget);
    expect(find.text(_title()), findsOneWidget);
  });

  for (final (screen, path, op) in [
    ('list', ClientPreferencesPaths.legalDocuments, _list),
    ('document', _documentPath, _get),
  ]) {
    testWidgets('offline with nothing downloaded: $screen retries', (
      tester,
    ) async {
      await _start();
      FakeCallControl.instance.failNextOffline(op);
      await _pump(tester, path: path);
      expect(
        tester.widget<DsAnswerPage>(find.byType(DsAnswerPage)).status,
        DsAnswerPageStatus.offline,
      );

      await _tap(tester, find.byType(DsButton));

      expect(find.byType(DsAnswerPage), findsNothing);
    });

    testWidgets('a server error: $screen says so', (tester) async {
      await _start();
      FakeCallControl.instance.failNext(op);
      await _pump(tester, path: path);

      expect(
        tester.widget<DsAnswerPage>(find.byType(DsAnswerPage)).status,
        DsAnswerPageStatus.error,
      );
    });
  }

  testWidgets('no published documents', (tester) async {
    await _start();
    _server.empty = true;
    await _pump(tester);

    expect(find.text('No documents yet'), findsOneWidget);
  });

  testWidgets('an announced version has a notice that opens it (A3)', (
    tester,
  ) async {
    await _start();
    _server.announce(
      _type,
      version: '2.0',
      effectiveAt: DateTime.now().add(const Duration(days: 14)),
    );
    final shell = await _pump(tester, path: _documentPath);

    expect(find.text('New version: ${_title()}'), findsOneWidget);
    expect(find.textContaining('in 14 days'), findsOneWidget);

    await _tap(tester, find.text('View'));

    expect(shell.pushedPaths, hasLength(1));
    expect(find.text(_body('2.0')), findsOneWidget);
    expect(find.text('View'), findsNothing);
  });

  test('the days to the new version are counted in Almaty', () {
    final effectiveAt = DateTime.utc(2026, 11, 30, 19);
    int days(DateTime now) => daysUntilEffective(effectiveAt, now: now);

    expect(days(DateTime.utc(2026, 11, 16, 20)), 14);
    expect(days(DateTime.utc(2026, 11, 30, 18, 59)), 1);
    expect(days(DateTime.utc(2026, 11, 30, 19)), 0);
  });

  testWidgets('both pages meet the accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await _start();
    await _pump(tester);
    await expectAccessibilityGuidelines(tester);
    await _tap(tester, find.text(_title()));
    await expectAccessibilityGuidelines(tester);
    handle.dispose();
  });

  testClientLayouts('the list', (tester, layout) async {
    await _start();
    await layout.pump(
      tester,
      routes: clientPreferencesLegalRoutes,
      path: ClientPreferencesPaths.legalDocuments,
    );
    expect(find.byType(DsSettingsRow), findsWidgets);
  });

  testClientLayouts('the document with a notice and a table', (
    tester,
    layout,
  ) async {
    await _start();
    _server
      ..announce(
        _type,
        version: '2.0',
        effectiveAt: DateTime.now().add(const Duration(days: 2)),
      )
      ..bodies[_type] = '## Data\n\n| A | B |\n| --- | --- |\n| 1 | 2 |';
    await layout.pump(
      tester,
      routes: clientPreferencesLegalRoutes,
      path: _documentPath,
    );
    expect(find.byType(DsBanner), findsOneWidget);
  });
}
