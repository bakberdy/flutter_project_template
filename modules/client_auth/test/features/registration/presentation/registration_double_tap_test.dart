// A double tap on "Continue" of registration step 1: the first tap opens
// step 2, the second lands on its "Create account", under the finger, while
// the step still enters. The app holds input until the step is in place, so
// the account form is never submitted by that tap.
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_ui_support.dart';
import '../../../support/registration_ui_support.dart';

void main() {
  testWidgets('a double tap on Continue does not press Create account', (
    tester,
  ) async {
    await openRegistration(tester);
    final l10n = await l10nOf(const Locale('en'));
    await tapAndSettle(tester, consentTerms());
    await tapAndSettle(tester, consentPrivacy());

    await tester.tap(registrationContinue(l10n));
    await pumpBetweenTaps(tester);
    expect(registrationCreate(l10n), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.tap(registrationCreate(l10n), warnIfMissed: false);
    await settleClient(tester);

    expect(find.text(l10n.registrationProfileHeadline), findsOneWidget);
    // Create account was not pressed: no inline error, no request.
    expect(find.text(l10n.registrationNameTooShort(2)), findsNothing);
    expect(
      sl<SampleRegistrationDataSource>().behavior.calls(
        SampleRegistrationDataSource.registerOp,
      ),
      0,
    );
  });
}
