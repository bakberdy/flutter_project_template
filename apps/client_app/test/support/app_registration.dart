import 'package:client_auth/client_auth.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fills the registration that is open in the real app up to its last step:
/// the required consents, then the name.
Future<void> fillRegistrationThroughTheApp(WidgetTester tester) async {
  final l10n = await ClientAuthLocalizations.delegate.load(const Locale('en'));
  final next = find.widgetWithText(DsButton, l10n.registrationContinue);

  for (final consent in sl<SampleConsentCatalog>().consents) {
    if (consent.isRequired) {
      await tapVisible(tester, find.text(consent.titles['en'] ?? ''));
    }
  }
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
