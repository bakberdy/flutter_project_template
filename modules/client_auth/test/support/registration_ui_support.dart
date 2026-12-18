import 'dart:async';

// What the registration UI tests share: opening the flow over a host page
// with the token of a new identity held, and driving its steps the way a
// person does (the checkbox, the name field).
import 'package:client_auth/client_auth.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_ui_support.dart';

/// Opens the registration over a host page (as the app stacks it over the
/// signed-out shell) with the token of a new identity held. [path] is a step of
/// the registration (`/test-sign-up/profile`).
Future<ClientTestRouter> openRegistration(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
  String path = registrationPath,

  /// Runs once the environment is up and before the flow opens: seed the
  /// sample data, hold or fail a call.
  void Function()? beforeOpen,
}) async {
  await createAuthEnvironment();
  holdRegistrationToken();
  beforeOpen?.call();
  final shell = await pumpClientRoutes(
    tester,
    routes: authUiRoutes,
    path: hostPath,
    locale: locale,
    size: size,
    textScale: textScale,
  );
  // The result of the flow is not needed here.
  unawaited(shell.root.pushPath<Object?>(path));
  await settleClient(tester);
  return shell;
}

Finder checkboxes() => find.byType(DsCheckbox);

/// The first required consent of the sample data (the Terms of Service).
Finder consentTerms() => checkboxes().at(0);

/// The second required consent (the Privacy Policy).
Finder consentPrivacy() => checkboxes().at(1);

/// The optional consent (news and offers), last.
Finder consentNews() => checkboxes().last;

DsCheckboxSelection selectionOf(WidgetTester tester, Finder checkbox) =>
    tester.widget<DsCheckbox>(checkbox).selection;

bool isEnabled(WidgetTester tester, Finder button) =>
    tester.widget<DsButton>(button).onPressed != null;

Finder registrationContinue(ClientAuthLocalizations l10n) =>
    buttonLabelled(l10n.registrationContinue);

Finder registrationCreate(ClientAuthLocalizations l10n) =>
    buttonLabelled(l10n.registrationSubmit);

Finder registrationNameField() => find.descendant(
  of: find.byType(DsTextField),
  matching: find.byType(EditableText),
);

Future<void> typeName(WidgetTester tester, String name) async {
  await tester.ensureVisible(registrationNameField());
  await typeInto(tester, registrationNameField(), name);
}

/// Ticks the required consents and arrives on the profile step.
Future<void> goToProfile(
  WidgetTester tester,
  ClientAuthLocalizations l10n,
) async {
  await tapAndSettle(tester, consentTerms());
  await tapAndSettle(tester, consentPrivacy());
  await tapAndSettle(tester, registrationContinue(l10n));
  expect(find.text(l10n.registrationProfileHeadline), findsOneWidget);
}
