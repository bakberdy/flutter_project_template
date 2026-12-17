// UI matrix of "Download my data" (BRQ-02 S6, R8, A10, A12; spec-102-8), on
// the real screen, bloc, use cases and repository; only the remote data
// source and the system browser (a plugin) are fakes.
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/data_export/data/api/exports.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);
const _suspended = ClientViewer.suspended(reason: 'Spam');
const _banned = ClientViewer.banned(reason: 'Fraud');

/// A restricted session keeps the export (`x-allow-restricted-session` of the
/// contract); a pending or finished deletion has no session left.
final _withSession = {_member, _unverifiedPhone, _suspended, _banned};

late ClientProfileLocalizations _en;

Finder _contents() => find.byType(DsListGroup);

Finder _action() => find.byType(DsBottomActionBar);

final _viewerMatrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the explanation and the list of contents',
    brq: 'BRQ-02 S6 step 1 (what the file holds)',
    when: _withSession,
    finder: _contents,
  ),
  ShownWhen(
    'the action of the export',
    brq: 'BRQ-02 S6',
    when: _withSession,
    finder: _action,
  ),
];

/// Where the export is (BRQ-02 section 4.6 "Export: None -> Preparing ->
/// Ready (link 7 days) -> Expired"; R8: one request per 24 h).
enum _Export { none, preparing, ready, expiredWithin24h, expiredAfter24h }

Finder _text(String text) => find.textContaining(text);

final _statusMatrix = <ShownWhen<_Export>>[
  ShownWhen(
    'the Request a copy action',
    brq: 'BRQ-02 S6 step 1, spec-102-8 "No export yet"',
    when: {_Export.none},
    finder: () => find.widgetWithText(DsButton, _en.dataExportRequest),
  ),
  ShownWhen(
    'the Preparing line',
    brq: 'BRQ-02 S6 step 2',
    when: {_Export.preparing},
    finder: () => _text(
      _en.dataExportPreparing('\u0000', '\u0001').split('\u0000').first,
    ),
  ),
  ShownWhen(
    'the Refresh status action',
    brq: 'BRQ-02 S6 step 2 (status is shown, preparing)',
    when: {_Export.preparing},
    finder: () => find.widgetWithText(DsButton, _en.dataExportRefresh),
  ),
  ShownWhen(
    'the Ready line with the end of the link',
    brq: 'BRQ-02 S6 step 3 (link valid 7 days)',
    when: {_Export.ready},
    finder: () => _text(_en.dataExportReady('\u0000').split('\u0000').first),
  ),
  ShownWhen(
    'the Download action',
    brq: 'BRQ-02 S6 step 3, AC14',
    when: {_Export.ready},
    finder: () => find.widgetWithText(DsButton, _en.dataExportDownload),
  ),
  ShownWhen(
    'the Expired line',
    brq: 'BRQ-02 S6 step 3, A12',
    when: {_Export.expiredWithin24h, _Export.expiredAfter24h},
    finder: () => find.text(_en.dataExportExpired),
  ),
  ShownWhen(
    'the Request a new copy action',
    brq: 'BRQ-02 A12, R8',
    when: {_Export.expiredWithin24h, _Export.expiredAfter24h},
    finder: () => find.widgetWithText(DsButton, _en.dataExportRequestNew),
  ),
  ShownWhen(
    'the time a new request is possible again',
    brq: 'BRQ-02 A12, R8 (one request per 24 h), spec-102-8',
    when: {_Export.expiredWithin24h},
    finder: () =>
        _text(_en.dataExportNextRequest('\u0000').split('\u0000').first),
  ),
];

Future<void> _seed(_Export export) async {
  switch (export) {
    case _Export.none:
      break;
    case _Export.preparing:
      await seedDataExport(UserDataExportStatus.preparing);
    case _Export.ready:
      await seedDataExport(UserDataExportStatus.ready);
    case _Export.expiredWithin24h:
      await seedDataExport(
        UserDataExportStatus.expired,
        requestedAgo: const Duration(days: 8),
        readyAgo: const Duration(days: 8),
        nextRequestIn: const Duration(hours: 5),
      );
    case _Export.expiredAfter24h:
      await seedDataExport(
        UserDataExportStatus.expired,
        requestedAgo: const Duration(days: 9),
        readyAgo: const Duration(days: 8),
      );
  }
}

Future<ClientTestRouter> _pump(
  WidgetTester tester,
  ClientViewer viewer, {
  Locale locale = const Locale('en'),
  _Export export = _Export.none,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  await tester.runAsync(() => _seed(export));
  return pumpClientRoutes(
    tester,
    routes: clientProfilePublicRoutes,
    path: ClientProfilePaths.dataExport,
    locale: locale,
  );
}

DsButton _actionButton(WidgetTester tester) => tester.widget<DsButton>(
  find.descendant(of: _action(), matching: find.byType(DsButton)),
);

FakeCallControl get _calls => FakeCallControl.instance;

void main() {
  setUpAll(() async => _en = await loadProfileL10n(const Locale('en')));

  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in _withSession) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await _pump(tester, viewer, locale: locale);
          expectShownWhen(_viewerMatrix, viewer);
        });
      }
    }

    // A guest, a deletion-pending and a deleted viewer never reach this
    // screen: the app route guard refuses the path, pinned by
    // apps/client_app/test/app_viewer_by_path_matrix_test.dart
    // (ClientProfilePaths.dataExport row, BRQ-01 R17).
  });

  group('what each state of the export shows and allows', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final export in _Export.values) {
        testWidgets('${export.name} in ${locale.languageCode}', (
          tester,
        ) async {
          await _pump(tester, _member, export: export, locale: locale);
          if (locale.languageCode == 'en') {
            expectShownWhen(_statusMatrix, export);
          }
          final enabled = _actionButton(tester).onPressed != null;
          expect(
            enabled,
            export != _Export.expiredWithin24h,
            reason:
                'Request a new copy is off inside the 24 h window (R8) and '
                'every other action is on',
          );
        });
      }
    }

    testWidgets('the file explanation lists what is in it and what is not', (
      tester,
    ) async {
      await _pump(tester, _member);
      expect(find.text(_en.dataExportIntro), findsOneWidget);
      expect(find.text(_en.dataExportContentProfile), findsOneWidget);
      expect(find.text(_en.dataExportContentEvents), findsOneWidget);
      expect(find.text(_en.dataExportContentMessages), findsOneWidget);
      expect(find.text(_en.dataExportContentReports), findsOneWidget);
      expect(find.text(_en.dataExportContentsFooter), findsOneWidget);
    });
  });

  group('requesting', () {
    testWidgets('Request a copy: the export is Preparing', (tester) async {
      await _pump(tester, _member);
      await tester.tap(find.text(_en.dataExportRequest));
      await settleClient(tester);
      expect(_calls.calls(FakeDataExportRemoteDataSource.requestOp), 1);
      expectShownWhen(_statusMatrix, _Export.preparing);
    });

    testWidgets(
      'a second request within 24 h shows the existing export (A10, R8)',
      (tester) async {
        // Another device: the export exists on the server, this one has no id.
        final env = await ClientFakeEnvironment.create(viewer: _member);
        addTearDown(env.dispose);
        sl<FakeDataExportRemoteDataSource>().seed(
          UserDataExportStatus.ready,
          requestedAgo: const Duration(hours: 3),
        );
        await pumpClientRoutes(
          tester,
          routes: clientProfilePublicRoutes,
          path: ClientProfilePaths.dataExport,
        );
        expectShownWhen(_statusMatrix, _Export.none);
        await tester.tap(find.text(_en.dataExportRequest));
        await settleClient(tester);
        expectShownWhen(_statusMatrix, _Export.ready);
        expect(_calls.calls(FakeDataExportRemoteDataSource.requestOp), 1);
      },
    );

    testWidgets('Request a new copy after 24 h starts a new export', (
      tester,
    ) async {
      await _pump(tester, _member, export: _Export.expiredAfter24h);
      await tester.tap(find.text(_en.dataExportRequestNew));
      await settleClient(tester);
      expectShownWhen(_statusMatrix, _Export.preparing);
    });

    testWidgets('Request a new copy inside 24 h sends nothing', (tester) async {
      await _pump(tester, _member, export: _Export.expiredWithin24h);
      await tester.tap(
        find.text(_en.dataExportRequestNew),
        warnIfMissed: false,
      );
      await settleClient(tester);
      expect(_calls.calls(FakeDataExportRemoteDataSource.requestOp), 0);
    });

    testWidgets('a failed request: reason in a Snackbar, state unchanged', (
      tester,
    ) async {
      await _pump(tester, _member);
      _calls.failNext(
        FakeDataExportRemoteDataSource.requestOp,
      );
      await tester.tap(find.text(_en.dataExportRequest));
      await settleClient(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      expectShownWhen(_statusMatrix, _Export.none);
    });
  });

  group('downloading', () {
    testWidgets('Download opens a fresh link in the system browser', (
      tester,
    ) async {
      await _pump(tester, _member, export: _Export.ready);
      await tester.tap(find.text(_en.dataExportDownload));
      await settleClient(tester);
      expect(_calls.calls(FakeDataExportRemoteDataSource.downloadOp), 1);
      expect(sl<FakeDataExportLauncher>().opened, [
        Uri.parse(sl<FakeDataExportRemoteDataSource>().downloadUrl),
      ]);
    });

    testWidgets('a link that expired meanwhile: reason shown, status Expired', (
      tester,
    ) async {
      await _pump(tester, _member, export: _Export.ready);
      sl<FakeDataExportRemoteDataSource>().expire();
      await tester.tap(find.text(_en.dataExportDownload));
      await settleClient(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(sl<FakeDataExportLauncher>().opened, isEmpty);
      expect(find.text(_en.dataExportExpired), findsOneWidget);
      expect(find.text(_en.dataExportDownload), findsNothing);
    });

    testWidgets('a link the system cannot open is reported', (tester) async {
      await _pump(tester, _member, export: _Export.ready);
      sl<FakeDataExportLauncher>().canOpen = false;
      await tester.tap(find.text(_en.dataExportDownload));
      await settleClient(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(_en.dataExportDownload), findsOneWidget);
    });
  });

  group('refreshing a preparing export', () {
    testWidgets('the file turns ready and Download appears', (tester) async {
      await _pump(tester, _member, export: _Export.preparing);
      sl<FakeDataExportRemoteDataSource>().finish();
      await tester.tap(find.text(_en.dataExportRefresh));
      await settleClient(tester);
      expectShownWhen(_statusMatrix, _Export.ready);
    });
  });

  group('load states', () {
    testWidgets('offline: the state with Retry and no export', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await tester.runAsync(() => seedDataExport(UserDataExportStatus.ready));
      _calls.failNextOffline(FakeDataExportRemoteDataSource.getOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.dataExport,
      );
      expect(find.text(_en.sessionsOfflineTitle), findsOneWidget);
      expect(find.text(_en.sessionsRetry), findsOneWidget);
      expect(_action(), findsNothing);
    });

    testWidgets('a server error: the error state with Retry', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await tester.runAsync(() => seedDataExport(UserDataExportStatus.ready));
      _calls.failNext(FakeDataExportRemoteDataSource.getOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.dataExport,
      );
      expect(find.text(_en.dataExportErrorTitle), findsOneWidget);
      expect(_action(), findsNothing);
    });

    testWidgets('an export the server forgot is "no export yet"', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await tester.runAsync(() => seedDataExport(UserDataExportStatus.ready));
      sl<FakeDataExportRemoteDataSource>().clear();
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.dataExport,
      );
      expectShownWhen(_statusMatrix, _Export.none);
    });

    testWidgets('first load shows the loading state, then the export', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await tester.runAsync(() => seedDataExport(UserDataExportStatus.ready));
      _calls.hold(FakeDataExportRemoteDataSource.getOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.dataExport,
      );
      expect(find.byType(DsAnswerPage), findsOneWidget);
      expect(_action(), findsNothing);
      _calls.release(FakeDataExportRemoteDataSource.getOp);
      await settleClient(tester);
      expectShownWhen(_statusMatrix, _Export.ready);
    });
  });

  group('layout', () {
    for (final export in [_Export.none, _Export.expiredWithin24h]) {
      testClientLayouts('download my data, ${export.name}', (
        tester,
        layout,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: _member);
        addTearDown(env.dispose);
        await tester.runAsync(() => _seed(export));
        await layout.pump(
          tester,
          routes: clientProfilePublicRoutes,
          path: ClientProfilePaths.dataExport,
        );
        expect(_action(), findsOneWidget);
      });
    }
  });
}
