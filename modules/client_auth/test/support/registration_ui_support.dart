import 'dart:async';

// What the registration UI tests share: opening the flow over a host page
// with the token of a new identity held, and driving its steps the way a
// person does (the checkbox, the calendar overlay, the name field).
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_ui_support.dart';

/// Opens the registration over a host page (as the app stacks it over the
/// guest shell) with the token of a new identity held. [path] is a step of
/// the registration (`/test-sign-up/birth-date`).
Future<ClientTestRouter> openRegistration(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
  String path = registrationPath,

  /// Runs once the environment is up and before the flow opens: seed the
  /// fakes, hold or fail a call.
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

/// The mandatory consent C1 (first) and the optional C5 (last).
Finder consentC1() => checkboxes().first;
Finder consentC5() => checkboxes().last;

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

/// Ticks C1 and goes on to the date of birth.
Future<void> goToBirthDate(
  WidgetTester tester,
  ClientAuthLocalizations l10n,
) async {
  await tapAndSettle(tester, consentC1());
  await tapAndSettle(tester, registrationContinue(l10n));
  expect(find.text(l10n.registrationBirthDateHeadline), findsOneWidget);
}

/// The calendar icon of the date of birth field.
Finder birthDateCalendar() => find.descendant(
  of: find.byType(DsDateField),
  matching: find.byType(DsIconButton),
);

/// Picks [date] in the calendar overlay: the year in the year grid, the day
/// in the month of today (the picker opens on it).
Future<void> pickBirthDate(
  WidgetTester tester,
  ClientAuthLocalizations l10n,
  DateTime date,
) async {
  final today = almatyToday();
  expect(date.month, today.month, reason: 'the picker opens on this month');
  await tapAndSettle(tester, birthDateCalendar());
  expect(find.byType(DsDatePicker), findsOneWidget);
  if (date.year != today.year) {
    // The month and year heading (the picker opens on the month of the
    // value, or of today).
    final title = find.descendant(
      of: find.byType(DsDatePicker),
      matching: find.textContaining(RegExp(r'\b\d{4}\b')),
    );
    final shown = int.parse(
      RegExp(r'\d{4}')
              .firstMatch(
                (tester.widget<Text>(title.first).data) ?? '',
              )
              ?.group(0) ??
          '${today.year}',
    );
    await tapAndSettle(tester, title.first);
    final year = find.text('${date.year}');
    await tester.scrollUntilVisible(
      year,
      // Older years are above, newer ones below.
      date.year < shown ? -200 : 200,
      scrollable: find
          .descendant(
            of: find.byType(DsDatePicker),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tapAndSettle(tester, year);
  }
  await tapAndSettle(
    tester,
    find.descendant(
      of: find.byType(DsDatePicker),
      matching: find.text('${date.day}'),
    ),
  );
  await tapAndSettle(
    tester,
    buttonLabelled(l10n.registrationBirthDateConfirm),
  );
  expect(find.byType(DsDatePicker), findsNothing);
}

/// Ticks C1, picks [dateOfBirth] (an adult by default) and arrives on the
/// profile step. [viaCalendar] false hands the date to the bloc instead of
/// driving the calendar overlay (for tests whose subject is not the date).
Future<void> goToProfile(
  WidgetTester tester,
  ClientAuthLocalizations l10n, {
  DateTime? dateOfBirth,
  bool viaCalendar = true,
}) async {
  await fillBirthDate(
    tester,
    l10n,
    dateOfBirth: dateOfBirth,
    viaCalendar: viaCalendar,
  );
  await tapAndSettle(tester, registrationContinue(l10n));
  expect(find.text(l10n.registrationProfileHeadline), findsOneWidget);
}

/// Reaches the date of birth and fills it ([dateOfBirth], 30 years ago by
/// default), picked in the calendar or set on the bloc: "Continue" is
/// enabled and not tapped.
Future<void> fillBirthDate(
  WidgetTester tester,
  ClientAuthLocalizations l10n, {
  DateTime? dateOfBirth,
  bool viaCalendar = true,
}) async {
  final today = almatyToday();
  await goToBirthDate(tester, l10n);
  final date = dateOfBirth ?? DateTime(today.year - 30, today.month);
  if (viaCalendar) {
    await pickBirthDate(tester, l10n, date);
  } else {
    tester
        .element(find.byType(DsDateField))
        .read<RegistrationBloc>()
        .add(RegistrationEvent.dateOfBirthChanged(date));
    await settleClient(tester);
  }
}
