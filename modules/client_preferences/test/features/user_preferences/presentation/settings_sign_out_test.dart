// "Log out" in Settings: an irreversible action asks first in a Dialog
// (project design rule), and confirming hands the sign-out to the shell
// (BRQ-01 FR-010).
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/preferences_ui_support.dart';

bool _loggedOutRequested(ClientTestRouter shell) => shell
    .coreNavigation
    .state
    .pendingCommands
    .any((command) => command.toString().contains('loggedOut'));

void main() {
  for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
    group('in ${locale.languageCode}', () {
      testWidgets('the row asks before it logs out; Cancel changes nothing', (
        tester,
      ) async {
        final l10n = await loadPreferencesL10n(locale);
        final shell = await pumpPreferences(
          tester,
          const ClientViewer.signedIn(),
          locale: locale,
        );
        await tester.tap(find.text(l10n.settingsSignOut));
        await settleClient(tester);
        expect(find.text(l10n.settingsSignOutDialogTitle), findsOneWidget);
        expect(find.text(l10n.settingsSignOutDialogMessage), findsOneWidget);
        await tester.tap(find.text(l10n.dismiss));
        await settleClient(tester);
        expect(find.text(l10n.settingsSignOutDialogTitle), findsNothing);
        expect(_loggedOutRequested(shell), isFalse);
      });

      testWidgets('confirming hands the sign-out to the shell', (
        tester,
      ) async {
        final l10n = await loadPreferencesL10n(locale);
        final shell = await pumpPreferences(
          tester,
          const ClientViewer.signedIn(),
          locale: locale,
        );
        await tester.tap(find.text(l10n.settingsSignOut));
        await settleClient(tester);
        // The dialog's own action, the last "Log out" on screen.
        await tester.tap(find.text(l10n.settingsSignOut).last);
        await settleClient(tester);
        expect(_loggedOutRequested(shell), isTrue);
      });
    });
  }

  testWidgets('it stays reachable when the settings fail to load', (
    tester,
  ) async {
    final l10n = await loadPreferencesL10n(const Locale('en'));
    final shell = await pumpPreferences(
      tester,
      const ClientViewer.signedIn(),
      seed: (_) => FakeCallControl.instance.failNext(
        FakeSettingsRemoteDataSource.getSettingsOp,
      ),
    );
    await tester.scrollUntilVisible(
      find.text(l10n.settingsSignOut),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // The row may stop at the very edge of the screen.
    await tester.ensureVisible(find.text(l10n.settingsSignOut));
    await settleClient(tester);
    await tester.tap(find.text(l10n.settingsSignOut));
    await settleClient(tester);
    expect(find.text(l10n.settingsSignOutDialogTitle), findsOneWidget);
    expect(_loggedOutRequested(shell), isFalse);
  });
}
