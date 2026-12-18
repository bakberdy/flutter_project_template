// The consents of Settings: what each shows, what a change sends and what a
// failure leaves.
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/preferences_ui_support.dart';

const _member = ClientViewer.signedIn();

Finder _checkbox(String code) => find.byKey(ValueKey(code));

bool _checked(WidgetTester tester, String code) =>
    tester.widget<DsCheckbox>(_checkbox(code)).selection ==
    DsCheckboxSelection.checked;

SampleSettingsDataSource get _server => sl<SampleSettingsDataSource>();

void main() {
  testWidgets('consents are checkboxes: the fixed one is on and locked', (
    tester,
  ) async {
    await pumpPreferences(tester, _member);
    expect(find.byType(DsCheckbox), findsNWidgets(3));
    expect(find.byType(DsSwitch), findsNothing);
    expect(_checked(tester, SampleSettingsDataSource.termsCode), isTrue);
    expect(_checked(tester, SampleSettingsDataSource.diagnosticsCode), isFalse);
    expect(
      tester
          .widget<DsCheckbox>(_checkbox(SampleSettingsDataSource.termsCode))
          .availability,
      DsFieldAvailability.disabled,
    );
  });

  testWidgets('a change is recorded and shown', (tester) async {
    await pumpPreferences(tester, _member);
    await tester.tap(_checkbox(SampleSettingsDataSource.diagnosticsCode));
    await settleClient(tester);
    expect(_checked(tester, SampleSettingsDataSource.diagnosticsCode), isTrue);
    expect(_server.recorded, ['diagnostics:true']);
  });

  testWidgets('a failure leaves the consent as it was and says so', (
    tester,
  ) async {
    await pumpPreferences(tester, _member);
    _server.calls.failNextOffline(SampleSettingsDataSource.recordConsentOp);
    await tester.tap(_checkbox(SampleSettingsDataSource.diagnosticsCode));
    await settleClient(tester);
    expect(_checked(tester, SampleSettingsDataSource.diagnosticsCode), isFalse);
    expect(_server.recorded, isEmpty);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('a consent whose text changed is off and says why', (
    tester,
  ) async {
    await pumpPreferences(
      tester,
      _member,
      seed: (server) => server.seed(productUpdatesResetForNewText: true),
    );
    final l10n = await loadPreferencesL10n(const Locale('en'));
    expect(_checked(tester, SampleSettingsDataSource.updatesCode), isFalse);
    expect(
      find.textContaining(l10n.settingsConsentReset, findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('a signed-out user sees no consents', (tester) async {
    await pumpPreferences(tester, ClientViewer.guest);
    expect(find.byType(DsCheckbox), findsNothing);
    expect(_server.calls.calls(SampleSettingsDataSource.consentsOp), 0);
  });
}
