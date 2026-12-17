import 'package:client_auth/client_auth.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fills the registration that is open in the real app up to its last step
/// (BRQ-01 S5.1-S5.4): the mandatory consent, an adult's date of birth, the
/// name. The date goes through the field's own callback: the calendar is
/// tested in `client_auth`.
Future<void> fillRegistrationThroughTheApp(WidgetTester tester) async {
  final l10n = await ClientAuthLocalizations.delegate.load(const Locale('en'));
  final next = find.widgetWithText(DsButton, l10n.registrationContinue);

  await tapVisible(tester, find.text(l10n.registrationC1Label));
  await tapVisible(tester, next);

  tester
      .widget<DsDateField>(find.byType(DsDateField))
      .onChanged
      ?.call(DateTime(1990, 5, 17));
  await settleApp(tester);
  await tapVisible(tester, next);

  await tester.enterText(
    find.descendant(
      of: find.byType(DsTextField),
      matching: find.byType(EditableText),
    ),
    'Aigerim',
  );
  await settleApp(tester);
}

/// Presses the button that creates the account.
Future<void> submitRegistrationThroughTheApp(WidgetTester tester) async {
  final l10n = await ClientAuthLocalizations.delegate.load(const Locale('en'));
  await tapVisible(
    tester,
    find.widgetWithText(DsButton, l10n.registrationSubmit),
  );
  await settleApp(tester, seconds: 3);
}
