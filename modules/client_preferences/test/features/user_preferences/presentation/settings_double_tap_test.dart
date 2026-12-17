// A double tap on "Log out" in Settings: the first tap opens the
// confirmation, the second lands on its own "Log out" while it is still
// sliding in. The app holds input until the sheet is in place, so the person
// is never signed out without seeing it.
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
  testWidgets('a double tap on Log out does not sign out', (tester) async {
    final l10n = await loadPreferencesL10n(const Locale('en'));
    final shell = await pumpPreferences(
      tester,
      const ClientViewer.signedIn(),
      size: clientPhoneSize,
    );
    final row = find.text(l10n.settingsSignOut);
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settleClient(tester);

    await tester.tap(row);
    await pumpBetweenTaps(tester);
    // The second tap reaches the sheet's own action as soon as it is on
    // screen, while the sheet still slides in.
    final action = find.text(l10n.settingsSignOut).last;
    for (
      var frame = 0;
      frame < 10 && tester.getCenter(action).dy > clientPhoneSize.height - 8;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.getCenter(action).dy, lessThan(clientPhoneSize.height));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.tap(action, warnIfMissed: false);
    await settleClient(tester);

    expect(_loggedOutRequested(shell), isFalse);
    expect(find.text(l10n.settingsSignOutDialogTitle), findsOneWidget);

    // Once it is in place, its action works.
    await tester.tap(find.text(l10n.settingsSignOut).last);
    await settleClient(tester);
    expect(_loggedOutRequested(shell), isTrue);
  });
}
