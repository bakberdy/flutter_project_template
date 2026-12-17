import 'dart:async';

import 'package:brand/brand_config.dart';
import 'package:client_auth/src/features/registration/data/mappers/registration_failure_mapper.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_age.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_auth/src/features/registration/presentation/screens/registration_birth_date_screen.dart';
import 'package:client_auth/src/features/registration/presentation/screens/registration_consents_screen.dart';
import 'package:client_auth/src/features/registration/presentation/screens/registration_profile_screen.dart';
import 'package:client_auth/src/features/registration/presentation/screens/registration_stop_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/package_assets.dart';
import '../../../../support/keyboard.dart';
import '../../../../support/registration_harness.dart';

/// 17 years and 364 days old today in Asia/Almaty.
DateTime _almost18() {
  final today = RegistrationAge.almatyDate(DateTime.now());
  return DateTime(today.year - 18, today.month, today.day + 1);
}

void main() {
  usePackageAssets();
  setUpAll(RegistrationHarness.setUpAll);

  late RegistrationHarness harness;

  setUp(() {
    harness = RegistrationHarness()..stubData();
    harness.tokenHolder.hold(registrationToken(DateTime.now()));
    harness.answerRegister(const Right('user-1'));
  });
  tearDown(() => harness.dispose());

  final continueButton = find
      .widgetWithText(DsButton, 'Continue')
      .hitTestable();
  final createButton = find.widgetWithText(DsButton, 'Create account');
  final c1 = find.widgetWithText(
    DsCheckbox,
    'I accept the Terms of Service and the Privacy Policy and consent to '
    'the processing of my personal data',
  );
  final c5 = find.widgetWithText(
    DsCheckbox,
    'I agree to receive news and offers from ${BrandConfig.appName}',
  );
  final nameInput = find.descendant(
    of: find.byType(DsTextField),
    matching: find.byType(EditableText),
  );

  bool enabled(WidgetTester tester, Finder button) =>
      tester.widget<DsButton>(button).onPressed != null;

  RegistrationBloc bloc(WidgetTester tester) => tester
      .element(find.byType(RegistrationConsentsScreen, skipOffstage: false))
      .read<RegistrationBloc>();

  /// Not pumpAndSettle: a snackbar's countdown would run out first.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Ticks C1, enters [dateOfBirth] and continues to the profile step.
  Future<void> toProfile(WidgetTester tester, {DateTime? dateOfBirth}) async {
    await tester.tap(c1);
    await tester.pump();
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    bloc(tester).add(
      RegistrationEvent.dateOfBirthChanged(dateOfBirth ?? DateTime(1990, 4)),
    );
    await tester.pumpAndSettle();
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
  }

  group('keyboard', () {
    testWidgets('the action of the date of birth sits on the keyboard and '
        'works without closing it', (tester) async {
      await harness.pump(tester);
      await tester.tap(c1);
      await tester.pump();
      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byType(DsDateField),
          matching: find.byType(EditableText),
        ),
        '10121990',
      );
      await openKeyboard(tester);

      expect(gapAboveKeyboard(tester, continueButton), DsSpacing.spacing8);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();
      expect(find.byType(RegistrationProfileScreen), findsOneWidget);
    });

    testWidgets('"Create account" sits on the keyboard; Done only hides it', (
      tester,
    ) async {
      await harness.pump(tester);
      await toProfile(tester);
      await tester.enterText(nameInput, 'Aigerim');
      await openKeyboard(tester);

      expect(gapAboveKeyboard(tester, createButton), DsSpacing.spacing8);

      expect(tester.testTextInput.isVisible, isTrue);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse);
      verifyNever(() => harness.repository.register(any()));
    });
  });

  group('consents (S5.1–S5.2)', () {
    testWidgets('Continue waits for C1; C5 alone is not enough (A13, AC9)', (
      tester,
    ) async {
      await harness.pump(tester);

      expect(find.byType(RegistrationConsentsScreen), findsOneWidget);
      expect(
        tester.widget<DsCheckbox>(c1).selection,
        DsCheckboxSelection.unchecked,
      );
      expect(
        tester.widget<DsCheckbox>(c5).selection,
        DsCheckboxSelection.unchecked,
      );
      expect(enabled(tester, continueButton), isFalse);

      await tester.tap(c5);
      await tester.pump();
      expect(enabled(tester, continueButton), isFalse);

      await tester.tap(c1);
      await tester.pump();
      expect(enabled(tester, continueButton), isTrue);

      await tester.tap(continueButton);
      await tester.pumpAndSettle();
      expect(find.byType(RegistrationBirthDateScreen), findsOneWidget);
    });

    testWidgets('shows the step indicator at step 1 of 3', (tester) async {
      await harness.pump(tester);

      final indicator = tester.widget<DsStepIndicator>(
        find.byType(DsStepIndicator),
      );
      expect(indicator.count, 3);
      expect(indicator.currentIndex, 0);
    });

    testWidgets('the Terms link opens its title and summary', (tester) async {
      await harness.pump(tester);

      await tester.tap(find.widgetWithText(DsLink, 'Terms of Service'));
      await tester.pumpAndSettle();

      expect(find.byType(DsBottomSheet<void>), findsOneWidget);
      expect(find.text('Title termsOfService'), findsOneWidget);
      expect(
        find.textContaining('The Terms of Service set out how the app works'),
        findsOneWidget,
      );
    });

    testWidgets('the consent documents open their sheets (D4)', (tester) async {
      await harness.pump(tester);

      await tester.tap(
        find.widgetWithText(
          DsLink,
          'Consent to the processing of personal data',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Title personalDataConsent'), findsOneWidget);
      expect(
        find.textContaining(
          'By giving this consent you allow ${BrandConfig.appName}',
        ),
        findsOneWidget,
      );
      Navigator.of(tester.element(find.text('Title personalDataConsent')))
          .pop();
      await tester.pumpAndSettle();

      await tester.tap(
        find.widgetWithText(DsLink, 'Consent to receive news and offers'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Title consentC5Marketing'), findsOneWidget);
    });

    testWidgets('back closes the registration', (tester) async {
      await harness.pump(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(DsAppBar),
          matching: find.byType(DsIconButton),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Shell'), findsOneWidget);
    });

    testWidgets('a failed load offers a retry', (tester) async {
      when(
        () => harness.catalogs.cities(languageCode: 'en'),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
      await harness.pump(tester);

      expect(find.text('Could not open the registration'), findsOneWidget);
      expect(c1, findsNothing);

      harness.stubData();
      await tester.tap(find.widgetWithText(DsButton, 'Retry'));
      await tester.pumpAndSettle();

      expect(c1, findsOneWidget);
    });

    testWidgets('Retry keeps the error and shows its loading state', (
      tester,
    ) async {
      when(
        () => harness.catalogs.cities(languageCode: 'en'),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
      await harness.pump(tester);

      harness.stubData();
      final cities = Completer<Either<Failure, List<CatalogCity>>>();
      when(
        () => harness.catalogs.cities(languageCode: 'en'),
      ).thenAnswer((_) => cities.future);
      await tester.tap(find.widgetWithText(DsButton, 'Retry'));
      await tester.pump();

      expect(find.text('Could not open the registration'), findsOneWidget);
      expect(
        tester.widget<DsButton>(find.byType(DsButton)).loading,
        isTrue,
      );

      cities.complete(const Right([almaty]));
      await tester.pumpAndSettle();
      expect(c1, findsOneWidget);
    });
  });

  group('date of birth (S5.3)', () {
    testWidgets('Continue waits for a date; a double tap opens one step', (
      tester,
    ) async {
      await harness.pump(tester);
      await tester.tap(c1);
      await tester.pump();
      await tester.tap(continueButton);
      await tester.tap(continueButton, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(
        find.byType(RegistrationBirthDateScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(enabled(tester, continueButton), isFalse);
    });

    testWidgets('an empty field opens the calendar 18 years back', (
      tester,
    ) async {
      await harness.pump(tester);
      await tester.tap(c1);
      await tester.pump();
      await tester.tap(continueButton);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(DsDateField),
          matching: find.byType(DsIconButton),
        ),
      );
      await tester.pumpAndSettle();

      final today = RegistrationAge.almatyDate(DateTime.now());
      final picker = tester.widget<DsDatePicker>(
        find.byType(DsDatePicker),
      );
      expect(picker.initialDate, isNull);
      expect(
        picker.initialDisplayDate,
        DateTime(today.year - RegistrationAge.minimum, today.month),
      );
    });

    testWidgets('an adult continues to the profile', (tester) async {
      await harness.pump(tester);
      await toProfile(tester);

      expect(find.byType(RegistrationProfileScreen), findsOneWidget);
    });
  });

  group('profile (S5.4–S5.5)', () {
    testWidgets('hides the interests without categories; city preselected', (
      tester,
    ) async {
      await harness.pump(tester);
      await toProfile(tester);

      expect(find.text('Interests'), findsNothing);
      expect(find.byType(DsFilterChip), findsNothing);
      expect(
        tester
            .widget<DsSelectField<String>>(
              find.byType(DsSelectField<String>),
            )
            .value,
        almaty.id,
      );
      // The interface language is never asked (S5.4).
      expect(find.textContaining('Language'), findsNothing);
    });

    testWidgets('offers the catalog interests', (tester) async {
      harness.stubData(categories: [volleyball]);
      await harness.pump(tester);
      await toProfile(tester);

      expect(find.text('Interests'), findsOneWidget);
      expect(find.widgetWithText(DsFilterChip, 'Volleyball'), findsOne);
    });

    testWidgets('a blank name shows an inline error and sends nothing', (
      tester,
    ) async {
      await harness.pump(tester);
      await toProfile(tester);

      await tester.enterText(nameInput, '  A ');
      await tester.tap(createButton);
      await settle(tester);

      expect(find.text('Enter at least 2 characters'), findsOneWidget);
      verifyNever(() => harness.repository.register(any()));
    });

    testWidgets('creates the account and signs in (D6)', (tester) async {
      await harness.pump(tester);
      await toProfile(tester);

      await tester.enterText(nameInput, 'Aigerim');
      await tester.tap(createButton);
      await settle(tester);

      verify(() => harness.repository.register(any())).called(1);
      expect(
        harness.navigation.state.nextCommand,
        isA<AuthenticatedNavigationCommand>(),
      );
    });

    testWidgets('a refused name is shown under the field', (tester) async {
      harness.answerRegister(
        Left(
          registrationBackendFailure('DISPLAY_NAME_NOT_ALLOWED')
              .toRegistrationFailure(),
        ),
      );
      await harness.pump(tester);
      await toProfile(tester);

      await tester.enterText(nameInput, 'Aigerim');
      await tester.tap(createButton);
      await settle(tester);

      expect(
        find.descendant(
          of: find.byType(DsTextField),
          matching: find.text(
            'This name is not allowed by the Community Rules. '
            'Choose another one.',
          ),
        ),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('an expired token returns to the phone step (D6)', (
      tester,
    ) async {
      harness.answerRegister(
        Left(
          registrationBackendFailure(
            'REGISTRATION_TOKEN_INVALID',
            statusCode: 410,
          ).toRegistrationFailure(),
        ),
      );
      await harness.pump(tester);
      await toProfile(tester);

      await tester.enterText(nameInput, 'Aigerim');
      await tester.tap(createButton);
      await settle(tester);

      expect(
        find.text('Your sign-in has expired. Enter your phone number again.'),
        findsOneWidget,
      );
      expect(harness.openedPaths, [ClientAuthPaths.signInWith(mode: 'signIn')]);
      expect(harness.tokenHolder.current, isNull);
    });

    final messages = <String, String>{
      'CONSENT_REQUIRED':
          'Accept the Terms of Service and the Privacy Policy to continue.',
      'RATE_LIMITED': 'Too many attempts. Try again later.',
      'SOMETHING_NEW': 'Something went wrong',
    };
    for (final MapEntry(key: code, value: message) in messages.entries) {
      testWidgets('$code shows its message and stays', (tester) async {
        harness.answerRegister(
          Left(registrationBackendFailure(code).toRegistrationFailure()),
        );
        await harness.pump(tester);
        await toProfile(tester);

        await tester.enterText(nameInput, 'Aigerim');
        await tester.tap(createButton);
        await settle(tester);

        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.textContaining(message),
          ),
          findsOneWidget,
        );
        expect(find.byType(RegistrationProfileScreen), findsOneWidget);
        expect(harness.navigation.state.nextCommand, isNull);
      });
    }

    /// Enters a valid name and creates the account answering [failure].
    Future<void> submitWith(WidgetTester tester, Failure failure) async {
      harness.answerRegister(Left(failure));
      await harness.pump(tester);
      await toProfile(tester, dateOfBirth: _almost18());
      await tester.enterText(nameInput, 'Aigerim');
      await tester.tap(createButton);
      await settle(tester);
    }

    testWidgets('under 18 is sent; the refusal stops the flow (A14, AC10)', (
      tester,
    ) async {
      await submitWith(
        tester,
        registrationBackendFailure(
          'UNDER_MINIMUM_AGE',
          statusCode: 403,
        ).toRegistrationFailure(),
      );
      await tester.pumpAndSettle();

      final sent =
          verify(() => harness.repository.register(captureAny()))
                  .captured
                  .single
              as RegistrationSubmission;
      expect(sent.dateOfBirth, _almost18());
      expect(find.byType(RegistrationStopScreen), findsOneWidget);
      expect(find.text('The app is for adults only'), findsOneWidget);
      expect(harness.tokenHolder.current, isNull);

      await tester.tap(find.text('Back to the app'));
      await tester.pumpAndSettle();
      expect(find.text('Shell'), findsOneWidget);
    });

    testWidgets('a blocked identity stops with the end date (A14)', (
      tester,
    ) async {
      await submitWith(
        tester,
        registrationBackendFailure(
          'REGISTRATION_BLOCKED',
          statusCode: 403,
          retryAt: DateTime(2026, 12, 27, 10),
        ).toRegistrationFailure(),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RegistrationStopScreen), findsOneWidget);
      expect(find.text('Registration is unavailable'), findsOneWidget);
      expect(
        find.text(
          'Registration with this number is unavailable until '
          'Sunday, December 27, 2026.',
        ),
        findsOneWidget,
      );
      expect(harness.tokenHolder.current, isNull);
    });

    final toSignIn = <String, (Failure, String)>{
      'IDENTITY_ALREADY_REGISTERED': (
        registrationBackendFailure(
          'IDENTITY_ALREADY_REGISTERED',
          statusCode: 409,
        ).toRegistrationFailure(),
        'This number already has an account. Sign in instead.',
      ),
      'a session that was not saved': (
        const RegistrationSessionNotSavedFailure(source: 'test'),
        'Your account has been created. Sign in to continue.',
      ),
    };
    for (final MapEntry(key: name, value: (failure, message))
        in toSignIn.entries) {
      testWidgets('$name clears the token and opens sign-in', (tester) async {
        await submitWith(tester, failure);

        expect(find.text(message), findsOneWidget);
        expect(harness.openedPaths, [
          ClientAuthPaths.signInWith(mode: 'signIn'),
        ]);
        expect(harness.tokenHolder.current, isNull);
      });
    }

    testWidgets('new document versions reload and ask for consent again', (
      tester,
    ) async {
      await submitWith(
        tester,
        registrationBackendFailure(
          'DOCUMENT_VERSION_NOT_CURRENT',
          statusCode: 409,
        ).toRegistrationFailure(),
      );
      expect(
        find.textContaining('The documents have been updated'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();

      verify(() => harness.legalDocuments.currentDocuments(languageCode: 'en'))
          .called(2);
      expect(find.byType(RegistrationConsentsScreen), findsOneWidget);
      expect(find.byType(RegistrationProfileScreen), findsNothing);
      expect(
        tester.widget<DsCheckbox>(c1).selection,
        DsCheckboxSelection.unchecked,
      );
      expect(enabled(tester, continueButton), isFalse);
    });

    testWidgets('a changed catalog reloads and stays on the profile', (
      tester,
    ) async {
      await submitWith(
        tester,
        registrationBackendFailure('CATALOG_ITEM_INVALID')
            .toRegistrationFailure(),
      );
      expect(find.textContaining('no longer available'), findsOneWidget);
      await tester.pumpAndSettle();

      verify(() => harness.catalogs.cities(languageCode: 'en')).called(2);
      expect(find.byType(RegistrationProfileScreen), findsOneWidget);
    });

    testWidgets('a rate limit on another day shows the date and time', (
      tester,
    ) async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      await submitWith(
        tester,
        registrationBackendFailure(
          'RATE_LIMITED',
          statusCode: 429,
          retryAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 14, 5),
        ).toRegistrationFailure(),
      );

      expect(find.textContaining('Try again on '), findsOneWidget);
      expect(find.textContaining(' at 2:05 PM.'), findsOneWidget);
    });
  });
}
