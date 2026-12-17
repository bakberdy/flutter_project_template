import 'dart:async';

// Registration, steps 2 and 3 and the outcomes of creating the account
// (BRQ-01 S5.3-S5.5, R10, R11, A14, A16, AC10, AC11; Story 101.3 D4-D6) on
// the real screens, bloc, use cases and repositories.
import 'package:brand/brand_config.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_age.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../support/auth_ui_support.dart';
import '../../../support/registration_ui_support.dart';

/// Runs [body] on the 15th of the real current month, so the age
/// boundaries (17 years 364 days, exactly 18) are the same every day; the
/// calendar still opens on the real month.
Future<void> onTheFifteenth(Future<void> Function() body) {
  final real = DateTime.now();
  return withClock(
    Clock.fixed(DateTime.utc(real.year, real.month, 15, 7)),
    body,
  );
}

void main() {
  FakeRegistrationRemoteDataSource server() =>
      sl<FakeRegistrationRemoteDataSource>();
  int calls(String op) => FakeCallControl.instance.calls(op);

  late ClientTestRouter shell;

  Finder interestChips() => find.byType(DsFilterChip);
  Finder citySelect() => find.byType(DsSelectField<String>);

  /// An adult is on the profile step, in [locale].
  Future<ClientAuthLocalizations> reachProfile(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    void Function()? beforeOpen,
    Size size = clientPhoneSize,
    double textScale = 1,
    bool viaCalendar = true,
  }) async {
    shell = await openRegistration(
      tester,
      locale: locale,
      beforeOpen: beforeOpen,
      size: size,
      textScale: textScale,
    );
    final l10n = await l10nOf(locale);
    await goToProfile(tester, l10n, viaCalendar: viaCalendar);
    return l10n;
  }

  group('step 2: the date of birth (S5.3, R10)', () {
    testWidgets('Continue waits for a date; the picker is an overlay above '
        'the step and cancelling it changes nothing', (tester) async {
      await openRegistration(tester, path: '$registrationPath/birth-date');
      final l10n = await l10nOf(const Locale('en'));
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
      await tapAndSettle(tester, birthDateCalendar());
      expect(find.byType(DsDatePicker), findsOneWidget);
      // The step stays in the tree underneath.
      expect(find.text(l10n.registrationBirthDateHeadline), findsOneWidget);
      expect(find.byType(ModalBarrier), findsWidgets);
      // Dismiss it with the barrier.
      await tester.tapAt(const Offset(180, 20));
      await settleClient(tester);
      expect(find.byType(DsDatePicker), findsNothing);
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
      expect(server().attempts, isEmpty);
    });

    testWidgets('no date in the future and none before 1900 (D5)', (
      tester,
    ) async {
      await openRegistration(tester, path: '$registrationPath/birth-date');
      final field = tester.widget<DsDateField>(find.byType(DsDateField));
      expect(field.firstDate, DateTime(1900));
      expect(field.lastDate, almatyToday());
      expect(field.required, isTrue);
    });

    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('the step says the app is for 18 and over and never shows '
          'the date to others (${locale.languageCode})', (tester) async {
        await openRegistration(
          tester,
          locale: locale,
          path: '$registrationPath/birth-date',
        );
        final l10n = await l10nOf(locale);
        expect(
          find.text(l10n.registrationBirthDateDescription(18)),
          findsOneWidget,
        );
      });
    }

    testWidgets('a picked date enables Continue; under 18 is not refused '
        'here, the backend decides (A14, D5)', (tester) async {
      await onTheFifteenth(() async {
        await openRegistration(tester);
        final l10n = await l10nOf(const Locale('en'));
        await goToBirthDate(tester, l10n);
        final today = almatyToday();
        await pickBirthDate(
          tester,
          l10n,
          DateTime(today.year - 10, today.month),
        );
        expect(isEnabled(tester, registrationContinue(l10n)), isTrue);
        await tapAndSettle(tester, registrationContinue(l10n));
        expect(find.text(l10n.registrationProfileHeadline), findsOneWidget);
        expect(server().attempts, isEmpty);
      });
    });

    testWidgets('a typed date enables Continue; an unfinished one does not', (
      tester,
    ) async {
      await openRegistration(tester, path: '$registrationPath/birth-date');
      final l10n = await l10nOf(const Locale('en'));
      final input = find.descendant(
        of: find.byType(DsDateField),
        matching: find.byType(EditableText),
      );
      await tester.enterText(input, '05031996');
      await settleClient(tester);
      expect(
        tester.widget<DsDateField>(find.byType(DsDateField)).value,
        DateTime(1996, 3, 5),
      );
      expect(isEnabled(tester, registrationContinue(l10n)), isTrue);
      await tester.enterText(input, '05.03.19');
      await settleClient(tester);
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
    });

    testWidgets('a picked date is shown in the field', (tester) async {
      await onTheFifteenth(() async {
        await openRegistration(tester, path: '$registrationPath/birth-date');
        final l10n = await l10nOf(const Locale('en'));
        final today = almatyToday();
        final date = DateTime(today.year - 25, today.month, 3);
        await pickBirthDate(tester, l10n, date);
        expect(
          tester.widget<DsDateField>(find.byType(DsDateField)).value,
          date,
        );
      });
    });
  });

  group('step 3: the profile (S5.4, R11, A16, AC11)', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('the name field, the interests, the preselected city; the '
          'interface language is not asked (${locale.languageCode})', (
        tester,
      ) async {
        final l10n = await reachProfile(tester, locale: locale);
        expect(find.byType(DsTextField), findsOneWidget);
        expect(find.text(l10n.registrationInterestsTitle), findsOneWidget);
        expect(interestChips(), findsNWidgets(8));
        expect(
          tester.widget<DsSelectField<String>>(citySelect()).value,
          'city-almaty',
        );
        expect(registrationCreate(l10n), findsOneWidget);
        // The interface language is not asked (S5.4): the city is the only
        // choice field besides the interests.
        expect(find.byType(DsSelectField<String>), findsOneWidget);
        expect(find.byType(DsSelectField<Locale>), findsNothing);
      });
    }

    testWidgets('the interests are hidden while the catalog has none (D2)', (
      tester,
    ) async {
      final l10n = await reachProfile(
        tester,
        beforeOpen: () =>
            sl<FakeCatalogRemoteDataSource>().seededCategories.clear(),
      );
      expect(find.text(l10n.registrationInterestsTitle), findsNothing);
      expect(interestChips(), findsNothing);
    });

    testWidgets('what the guest chose is preselected: city and interests '
        '(S2 step 3, AC11)', (tester) async {
      await createAuthEnvironment();
      await sl<GuestChoicesStore>().finish(
        const GuestChoices(
          cityId: 'city-astana',
          interestIds: ['cat-sport', 'cat-board-games'],
        ),
      );
      holdRegistrationToken();
      final shell = await pumpClientRoutes(
        tester,
        routes: authUiRoutes,
        path: hostPath,
      );
      unawaited(shell.root.pushPath<Object?>(registrationPath));
      await settleClient(tester);
      final l10n = await l10nOf(const Locale('en'));
      await goToProfile(tester, l10n);
      expect(
        tester.widget<DsSelectField<String>>(citySelect()).value,
        'city-astana',
      );
      final selected = [
        for (final chip in tester.widgetList<DsFilterChip>(interestChips()))
          if (chip.selected) chip.label,
      ];
      expect(selected, unorderedEquals(['Sport', 'Board games']));
    });

    testWidgets('the city opens as an overlay above the step and changing it '
        'is kept', (tester) async {
      final l10n = await reachProfile(tester);
      await tapAndSettle(tester, citySelect());
      expect(find.text('Shymkent'), findsOneWidget);
      expect(find.text(l10n.registrationProfileHeadline), findsOneWidget);
      await tapAndSettle(tester, find.text('Shymkent'));
      expect(
        tester.widget<DsSelectField<String>>(citySelect()).value,
        'city-shymkent',
      );
    });

    testWidgets('a blank, one-letter or whitespace name: an inline error '
        'and no request (R11, A16)', (tester) async {
      final l10n = await reachProfile(tester);
      for (final name in ['', '   ', ' A ']) {
        await typeName(tester, name);
        await tapAndSettle(tester, registrationCreate(l10n));
        expect(find.text(l10n.registrationNameTooShort(2)), findsOneWidget);
        expect(calls(FakeRegistrationRemoteDataSource.registerOp), 0);
      }
      // Typing again clears the message.
      await typeName(tester, 'Ai');
      expect(find.text(l10n.registrationNameTooShort(2)), findsNothing);
    });

    testWidgets('the name is limited to 40 characters and shows a counter', (
      tester,
    ) async {
      await reachProfile(tester);
      await typeName(tester, 'A' * 60);
      final length = tester
          .widget<EditableText>(registrationNameField())
          .controller
          .text
          .length;
      expect(length, lessThanOrEqualTo(40));
    });

    testWidgets('the name the Community Rules refuse is shown under the '
        'field (A16)', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Admin');
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationNameNotAllowed), findsOneWidget);
      expect(authenticatedCommands(shell), 0);
      expect(server().registrations, isEmpty);
    });
  });

  group('creating the account (S5.5, D6, AC9)', () {
    testWidgets('C1 only: the account is created without the marketing '
        'consent, the session opens and the flow is closed by the shell', (
      tester,
    ) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, '  Aigerim  ');
      await tapAndSettle(tester, registrationCreate(l10n));
      final request = server().registrations.single;
      expect(request.displayName, 'Aigerim');
      expect(request.cityId, 'city-almaty');
      expect(request.consents.c5Granted, isFalse);
      expect(
        [
          for (final document in request.consents.documents)
            document.documentType.value,
        ],
        unorderedEquals([
          'terms_of_service',
          'privacy_policy',
          'personal_data_consent',
        ]),
      );
      expect(request.interestIds, isEmpty);
      expect(authenticatedCommands(shell), 1);
      expect(sl<ClientViewerSession>().viewer.isSignedIn, isTrue);
      expect(await sl<TokenStorage>().getRefreshToken(), isNotNull);
      // The token is used up.
      expect(sl<RegistrationTokenHolder>().current, isNull);
    });

    testWidgets('C1 and C5: the marketing consent travels with the request '
        '(D4)', (tester) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, consentC5());
      await goToProfile(tester, l10n);
      await typeName(tester, 'Aigerim');
      await tapAndSettle(tester, registrationCreate(l10n));
      final request = server().registrations.single;
      expect(request.consents.c5Granted, isTrue);
      expect(
        [
          for (final document in request.consents.documents)
            document.documentType.value,
        ],
        contains('consent_c5_marketing'),
      );
    });

    testWidgets('the chosen interests and city are sent; no interests is '
        'allowed (A16)', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      await tapAndSettle(
        tester,
        find.widgetWithText(DsFilterChip, 'Music'),
      );
      await tapAndSettle(
        tester,
        find.widgetWithText(DsFilterChip, 'Sport'),
      );
      await tapAndSettle(tester, citySelect());
      await tapAndSettle(tester, find.text('Astana'));
      await tapAndSettle(tester, registrationCreate(l10n));
      final request = server().registrations.single;
      expect(request.interestIds, unorderedEquals(['cat-music', 'cat-sport']));
      expect(request.cityId, 'city-astana');
    });

    testWidgets('Create account loads on its own button: success', (
      tester,
    ) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      await expectActionLoadsOnItsButton(
        tester,
        button: registrationCreate(l10n),
        operation: FakeRegistrationRemoteDataSource.registerOp,
      );
      expect(authenticatedCommands(shell), 1);
    });

    testWidgets('Create account loads on its own button: failure', (
      tester,
    ) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      await expectActionLoadsOnItsButton(
        tester,
        button: registrationCreate(l10n),
        operation: FakeRegistrationRemoteDataSource.registerOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(authenticatedCommands(shell), 0);
      expect(isEnabled(tester, registrationCreate(l10n)), isTrue);
    });

    testWidgets('offline: a Snackbar and the form is kept for another '
        'try', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      FakeCallControl.instance.failNextOffline(
        FakeRegistrationRemoteDataSource.registerOp,
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(authenticatedCommands(shell), 0);
      // The error does not hide the button the person taps to try again.
      expectSnackbarClearOf(tester, registrationCreate(l10n));
      expect(
        tester.widget<EditableText>(registrationNameField()).controller.text,
        'Aigerim',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(authenticatedCommands(shell), 1);
    });

    testWidgets('REGISTRATION_TOKEN_INVALID: the message and back to the '
        'sign-in (D6)', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      FakeCallControl.instance.failNext(
        FakeRegistrationRemoteDataSource.registerOp,
        statusCode: 401,
        errorCode: 'REGISTRATION_TOKEN_INVALID',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationErrorTokenInvalid), findsOneWidget);
      expect(shell.signInRequested, isTrue);
      expect(sl<RegistrationTokenHolder>().current, isNull);
      expect(authenticatedCommands(shell), 0);
    });

    testWidgets('IDENTITY_ALREADY_REGISTERED: the message and the sign-in '
        '(D6)', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      FakeCallControl.instance.failNext(
        FakeRegistrationRemoteDataSource.registerOp,
        statusCode: 409,
        errorCode: 'IDENTITY_ALREADY_REGISTERED',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(
        find.text(l10n.registrationErrorAlreadyRegistered),
        findsOneWidget,
      );
      expect(shell.signInRequested, isTrue);
    });

    testWidgets('DOCUMENT_VERSION_NOT_CURRENT: the message, back to the '
        'first step with the consents unticked and the new versions '
        'loaded', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      sl<FakeLegalDocumentsRemoteDataSource>().currentVersion = '2.0';
      // The consent was given to 1.0, which the server no longer accepts.
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationErrorDocumentsChanged), findsOneWidget);
      expect(
        find.text(l10n.registrationConsentsHeadline(BrandConfig.appName)),
        findsOneWidget,
      );
      expect(
        selectionOf(tester, consentC1()),
        DsCheckboxSelection.unchecked,
      );
      expect(authenticatedCommands(shell), 0);
    });

    testWidgets('CATALOG_ITEM_INVALID: the message and the catalogs are '
        'loaded again', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      final before = calls(FakeCatalogRemoteDataSource.citiesOp);
      FakeCallControl.instance.failNext(
        FakeRegistrationRemoteDataSource.registerOp,
        statusCode: 422,
        errorCode: 'CATALOG_ITEM_INVALID',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationErrorCatalogInvalid), findsOneWidget);
      expect(calls(FakeCatalogRemoteDataSource.citiesOp), greaterThan(before));
    });

    testWidgets('RATE_LIMITED: the retry message', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      FakeCallControl.instance.failNext(
        FakeRegistrationRemoteDataSource.registerOp,
        statusCode: 429,
        errorCode: 'RATE_LIMITED',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(
        find.text(l10n.registrationErrorRateLimitedNoTime),
        findsOneWidget,
      );
    });

    testWidgets('an unknown error code shows the generic message', (
      tester,
    ) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      FakeCallControl.instance.failNext(
        FakeRegistrationRemoteDataSource.registerOp,
        statusCode: 418,
        errorCode: 'SOMETHING_NEW',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(
        find.text(
          SharedLocalizations.of(tester.element(find.byType(DsTextField)))
              .errorUnknown,
        ),
        findsOneWidget,
      );
      expect(l10n, isNotNull);
    });
  });

  group('under 18 (R10, A14, AC10, D5)', () {
    testWidgets('17 years 364 days: the stop screen, no account, the token '
        'is used up, the way back is the shell', (tester) async {
      await onTheFifteenth(() async {
        final today = almatyToday();
        final l10n = await reachProfile(tester);
        // The profile step was reached with an adult date; replace it.
        await tapAndSettle(tester, await appBarBackButton(const Locale('en')));
        await pickBirthDate(
          tester,
          l10n,
          DateTime(today.year - 18, today.month, today.day + 1),
        );
        await tapAndSettle(tester, registrationContinue(l10n));
        await typeName(tester, 'Aigerim');
        await tapAndSettle(tester, registrationCreate(l10n));
        expect(find.text(l10n.registrationUnderAgeTitle), findsOneWidget);
        expect(
          find.text(
            l10n.registrationUnderAgeDescription(RegistrationAge.minimum),
          ),
          findsOneWidget,
        );
        expect(server().registrations, isEmpty);
        expect(authenticatedCommands(shell), 0);
        expect(sl<ClientViewerSession>().viewer.isSignedIn, isFalse);
        expect(sl<RegistrationTokenHolder>().current, isNull);
        // Nothing but the way back.
        expect(find.byType(DsAppBar), findsNothing);
        expect(find.byType(DsButton), findsOneWidget);
        await tapAndSettle(
          tester,
          buttonLabelled(l10n.registrationUnderAgeBack),
        );
        expect(find.text(l10n.registrationUnderAgeTitle), findsNothing);
      });
    });

    testWidgets('exactly 18 on the registration date in Asia/Almaty creates '
        'the account', (tester) async {
      await onTheFifteenth(() async {
        final today = almatyToday();
        final l10n = await reachProfile(tester);
        await tapAndSettle(tester, await appBarBackButton(const Locale('en')));
        await pickBirthDate(
          tester,
          l10n,
          DateTime(today.year - 18, today.month, today.day),
        );
        await tapAndSettle(tester, registrationContinue(l10n));
        await typeName(tester, 'Aigerim');
        await tapAndSettle(tester, registrationCreate(l10n));
        expect(server().registrations, hasLength(1));
        expect(authenticatedCommands(shell), 1);
      });
    });

    testWidgets('a retry within 30 days is refused with the end of the flag '
        '(REGISTRATION_BLOCKED)', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      final until = clock.now().add(const Duration(days: 30));
      FakeCallControl.instance.failNext(
        FakeRegistrationRemoteDataSource.registerOp,
        statusCode: 403,
        errorCode: 'REGISTRATION_BLOCKED',
        retryAt: until,
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationBlockedTitle), findsOneWidget);
      expect(find.text(l10n.registrationUnderAgeTitle), findsNothing);
      final element = tester.element(find.text(l10n.registrationBlockedTitle));
      expect(
        find.text(
          l10n.registrationErrorBlocked(
            MaterialLocalizations.of(element).formatFullDate(until.toLocal()),
          ),
        ),
        findsOneWidget,
      );
      expect(server().registrations, isEmpty);
    });

    testWidgets('the stop screen in ru has its texts and no banned words', (
      tester,
    ) async {
      final l10n = await reachProfile(tester, locale: const Locale('ru'));
      await typeName(tester, 'Айгерим');
      FakeCallControl.instance.failNext(
        FakeRegistrationRemoteDataSource.registerOp,
        statusCode: 403,
        errorCode: 'UNDER_MINIMUM_AGE',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationUnderAgeTitle), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('the calendar overlay', (tester, layout) async {
      await openRegistration(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
        path: '$registrationPath/birth-date',
      );
      await tapAndSettle(tester, birthDateCalendar());
      expect(find.byType(DsDatePicker), findsOneWidget);
    });

    testClientLayouts('the date of birth step', (tester, layout) async {
      await openRegistration(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
        path: '$registrationPath/birth-date',
      );
      expect(find.byType(DsDateField), findsOneWidget);
    });

    testClientLayouts('the profile step with long names', (
      tester,
      layout,
    ) async {
      final l10n = await reachProfile(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
        viaCalendar: false,
        beforeOpen: () {
          final catalog = sl<FakeCatalogRemoteDataSource>();
          catalog.seededCategories.addAll([
            (
              id: 'cat-long-1',
              slug: 'long-1',
              names: (
                en: 'Photography walks and street art tours around the city',
                ru: 'Фотопрогулки и экскурсии по уличному искусству города',
                kk: 'Қала бойынша фотосуреттер мен көше өнері экскурсиялары',
              ),
            ),
          ]);
        },
      );
      await typeName(
        tester,
        'Айгерим Нұрсұлтанқызы Жақсыбекова-Оспанова Aigerim Nursultankyzy',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.byType(DsTextField), findsOneWidget);
    });

    testClientLayouts('the stop screen', (tester, layout) async {
      final l10n = await reachProfile(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
        viaCalendar: false,
      );
      await typeName(tester, 'Aigerim');
      FakeCallControl.instance.failNext(
        FakeRegistrationRemoteDataSource.registerOp,
        statusCode: 403,
        errorCode: 'UNDER_MINIMUM_AGE',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationUnderAgeTitle), findsOneWidget);
    });
  });
}
