// The loading-button rule on every action of "Download my data": the button
// that started the request alone shows the loading state, a second tap sends
// nothing, nothing else spins.
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

const _fail = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

Future<ClientProfileLocalizations> _pump(
  WidgetTester tester, {
  DataExportStatus? export,
}) async {
  final env = await ClientFakeEnvironment.create(
    viewer: const ClientViewer.signedIn(),
  );
  addTearDown(env.dispose);
  if (export != null) {
    await tester.runAsync(
      () => seedDataExport(export),
    );
  }
  await pumpClientRoutes(
    tester,
    routes: clientProfilePublicRoutes,
    path: ClientProfilePaths.dataExport,
  );
  return loadProfileL10n(const Locale('en'));
}

Finder _button(String label) => find.widgetWithText(DsButton, label);

void main() {
  for (final failWith in [null, _fail]) {
    final outcome = failWith == null ? 'succeeds' : 'fails';

    testWidgets('Request a copy, a request that $outcome', (tester) async {
      final l10n = await _pump(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _button(l10n.dataExportRequest),
        operation: SampleDataExportRemoteDataSource.requestOp,
        failWith: failWith,
      );
    });

    testWidgets('Request a new copy, a request that $outcome', (tester) async {
      final l10n = await _pump(
        tester,
        export: DataExportStatus.expired,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _button(l10n.dataExportRequestNew),
        operation: SampleDataExportRemoteDataSource.requestOp,
        failWith: failWith,
      );
    });

    testWidgets('Download, a download that $outcome', (tester) async {
      final l10n = await _pump(tester, export: DataExportStatus.ready);
      await expectActionLoadsOnItsButton(
        tester,
        button: _button(l10n.dataExportDownload),
        operation: SampleDataExportRemoteDataSource.downloadOp,
        failWith: failWith,
      );
    });

    testWidgets('Refresh status, a reload that $outcome', (tester) async {
      final l10n = await _pump(tester, export: DataExportStatus.preparing);
      await expectActionLoadsOnItsButton(
        tester,
        button: _button(l10n.dataExportRefresh),
        operation: SampleDataExportRemoteDataSource.getOp,
        failWith: failWith,
      );
    });

    testWidgets('Retry of the load state, a retry that $outcome', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(
        viewer: const ClientViewer.signedIn(),
      );
      addTearDown(env.dispose);
      await tester.runAsync(() => seedDataExport(DataExportStatus.ready));
      FakeCallControl.instance.failNext(SampleDataExportRemoteDataSource.getOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.dataExport,
      );
      final l10n = await loadProfileL10n(const Locale('en'));
      await expectActionLoadsOnItsButton(
        tester,
        button: _button(l10n.sessionsRetry),
        operation: SampleDataExportRemoteDataSource.getOp,
        failWith: failWith,
      );
    });
  }
}
