// The legal documents: the list, one document, its language and the failures.
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../support/preferences_ui_support.dart';

SampleLegalDocumentsDataSource get _server =>
    sl<SampleLegalDocumentsDataSource>();

void main() {
  testWidgets('the list shows each document with its version', (tester) async {
    await pumpPreferences(
      tester,
      ClientViewer.guest,
      path: ClientPreferencesPaths.legalDocuments,
    );
    expect(find.text('Terms of use'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.byType(DsSettingsRow), findsNWidgets(2));
  });

  testWidgets('a document opens and says it is a placeholder', (tester) async {
    await pumpPreferences(
      tester,
      ClientViewer.guest,
      path: ClientPreferencesPaths.legalDocumentOf(code: 'terms'),
    );
    expect(find.text('Terms of use'), findsWidgets);
    expect(find.textContaining('placeholder'), findsWidgets);
  });

  testWidgets('another language asks for the same document again', (
    tester,
  ) async {
    await pumpPreferences(
      tester,
      ClientViewer.guest,
      path: ClientPreferencesPaths.legalDocumentOf(code: 'terms'),
    );
    final before = _server.calls.calls(SampleLegalDocumentsDataSource.getOp);
    await tester.tap(find.text('Русский').first);
    await settleClient(tester);
    expect(
      _server.calls.calls(SampleLegalDocumentsDataSource.getOp),
      before + 1,
    );
    expect(find.text('Условия использования'), findsWidgets);
  });

  testWidgets('no documents: an empty state', (tester) async {
    await pumpPreferences(
      tester,
      ClientViewer.guest,
      path: ClientPreferencesPaths.legalDocuments,
      seedLegal: (server) => server.empty = true,
    );
    final l10n = await loadPreferencesL10n(const Locale('en'));
    expect(find.text(l10n.legalEmptyTitle), findsOneWidget);
  });

  testWidgets('a failed load can be retried', (tester) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    _server.calls.failNextOffline(SampleLegalDocumentsDataSource.listOp);
    await pumpClientRoutes(
      tester,
      routes: preferencesTestRoutes,
      path: ClientPreferencesPaths.legalDocuments,
    );
    final l10n = await loadPreferencesL10n(const Locale('en'));
    expect(find.text(l10n.settingsOfflineTitle), findsOneWidget);
    await tester.tap(find.text(l10n.settingsRetry));
    await settleClient(tester);
    expect(find.text('Terms of use'), findsOneWidget);
  });
}
