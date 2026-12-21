import 'dart:async';

import 'package:client_auth/src/features/registration/data/mappers/registration_failure_mapper.dart';
import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/presentation/screens/registration_consents_screen.dart';
import 'package:client_auth/src/features/registration/presentation/screens/registration_profile_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../design_system/test/support/package_assets.dart';
import '../../../../support/keyboard.dart';
import '../../../../support/registration_harness.dart';

void main() {
  usePackageAssets();
  setUpAll(RegistrationHarness.setUpAll);

  late RegistrationHarness harness;

  setUp(() {
    harness = RegistrationHarness()..stubData();
    harness.registrationTokens.hold(registrationToken(DateTime.now()));
    harness.answerRegister(const Right('user-1'));
  });
  tearDown(() => harness.dispose());

  final continueButton = find
      .widgetWithText(DsButton, 'Continue')
      .hitTestable();
  final createButton = find.widgetWithText(DsButton, 'Create account');
  final terms = find.widgetWithText(DsCheckbox, 'Terms of use');
  final privacy = find.widgetWithText(DsCheckbox, 'Privacy policy');
  final news = find.widgetWithText(DsCheckbox, 'News and offers');
  final nameInput = find.descendant(
    of: find.byType(DsTextField),
    matching: find.byType(EditableText),
  );

  bool enabled(WidgetTester tester, Finder button) =>
      tester.widget<DsButton>(button).onPressed != null;

  /// Not pumpAndSettle: a snackbar's countdown would run out first.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Ticks the required consents and continues to the profile step.
  Future<void> toProfile(WidgetTester tester) async {
    await tester.tap(terms);
    await tester.pump();
    await tester.tap(privacy);
    await tester.pump();
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
  }

  group('keyboard', () {
    testWidgets('"Create account" sits on the keyboard; Done creates it', (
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
      verify(() => harness.repository.register(any())).called(1);
    });
  });

  group('consents', () {
    testWidgets('Continue waits for the required consents', (tester) async {
      await harness.pump(tester);

      expect(find.byType(RegistrationConsentsScreen), findsOneWidget);
      for (final checkbox in [terms, privacy, news]) {
        expect(
          tester.widget<DsCheckbox>(checkbox).selection,
          DsCheckboxSelection.unchecked,
        );
      }
      expect(enabled(tester, continueButton), isFalse);

      // The optional consent alone is not enough.
      await tester.tap(news);
      await tester.pump();
      expect(enabled(tester, continueButton), isFalse);

      await tester.tap(terms);
      await tester.pump();
      expect(enabled(tester, continueButton), isFalse);

      await tester.tap(privacy);
      await tester.pump();
      expect(enabled(tester, continueButton), isTrue);

      await tester.tap(continueButton);
      await tester.pumpAndSettle();
      expect(find.byType(RegistrationProfileScreen), findsOneWidget);
    });

    testWidgets('an optional consent can be left unticked', (tester) async {
      await harness.pump(tester);

      await tester.tap(terms);
      await tester.pump();
      await tester.tap(privacy);
      await tester.pump();

      expect(
        tester.widget<DsCheckbox>(news).selection,
        DsCheckboxSelection.unchecked,
      );
      expect(enabled(tester, continueButton), isTrue);
    });

    testWidgets('shows the step indicator at step 1 of 2', (tester) async {
      await harness.pump(tester);

      final indicator = tester.widget<DsStepIndicator>(
        find.byType(DsStepIndicator),
      );
      expect(indicator.count, 2);
      expect(indicator.currentIndex, 0);
    });

    testWidgets('every consent has a link that opens its sheet', (
      tester,
    ) async {
      await harness.pump(tester);

      final links = find.widgetWithText(DsLink, 'Read the document');
      expect(links, findsNWidgets(currentConsents.length));

      for (var i = 0; i < currentConsents.length; i++) {
        await tester.ensureVisible(links.at(i));
        await tester.tap(links.at(i));
        await tester.pumpAndSettle();

        expect(find.byType(DsBottomSheet<void>), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(DsBottomSheet<void>),
            matching: find.text(currentConsents[i].title),
          ),
          findsOneWidget,
        );
        Navigator.of(tester.element(find.byType(DsBottomSheet<void>))).pop();
        await tester.pumpAndSettle();
      }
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
        () => harness.legalDocuments.currentConsents(languageCode: 'en'),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
      await harness.pump(tester);

      expect(find.text('Could not open the registration'), findsOneWidget);
      expect(terms, findsNothing);

      harness.stubData();
      await tester.tap(find.widgetWithText(DsButton, 'Retry'));
      await tester.pumpAndSettle();

      expect(terms, findsOneWidget);
    });

    testWidgets('Retry keeps the error and shows its loading state', (
      tester,
    ) async {
      when(
        () => harness.legalDocuments.currentConsents(languageCode: 'en'),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
      await harness.pump(tester);

      harness.stubData();
      final consents = Completer<Either<Failure, List<ConsentDocument>>>();
      when(
        () => harness.legalDocuments.currentConsents(languageCode: 'en'),
      ).thenAnswer((_) => consents.future);
      await tester.tap(find.widgetWithText(DsButton, 'Retry'));
      await tester.pump();

      expect(find.text('Could not open the registration'), findsOneWidget);
      expect(
        tester.widget<DsButton>(find.byType(DsButton)).loading,
        isTrue,
      );

      consents.complete(const Right(currentConsents));
      await tester.pumpAndSettle();
      expect(terms, findsOneWidget);
    });
  });

  group('profile', () {
    testWidgets('asks for the name only', (tester) async {
      await harness.pump(tester);
      await toProfile(tester);

      expect(find.byType(DsTextField), findsOneWidget);
      expect(find.byType(DsFilterChip), findsNothing);
      expect(find.byType(DsSelectField<String>), findsNothing);
      final indicator = tester.widget<DsStepIndicator>(
        find.byType(DsStepIndicator),
      );
      expect(indicator.currentIndex, 1);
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

    testWidgets('creates the account and signs in', (tester) async {
      await harness.pump(tester);
      await toProfile(tester);

      await tester.enterText(nameInput, 'Aigerim');
      await tester.tap(createButton);
      await settle(tester);

      verify(() => harness.repository.register(any())).called(1);
      expect(
        harness.navigation.sent.firstOrNull,
        isA<AuthenticatedCommand>(),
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
            'This name cannot be used. Choose another one.',
          ),
        ),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('an expired token returns to the phone step', (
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
      expect(harness.registrationTokens.current, isNull);
    });

    final messages = <String, String>{
      'CONSENT_REQUIRED': 'Accept the required documents to continue.',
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
        expect(harness.navigation.sent.firstOrNull, isNull);
      });
    }

    /// Enters a valid name and creates the account answering [failure].
    Future<void> submitWith(WidgetTester tester, Failure failure) async {
      harness.answerRegister(Left(failure));
      await harness.pump(tester);
      await toProfile(tester);
      await tester.enterText(nameInput, 'Aigerim');
      await tester.tap(createButton);
      await settle(tester);
    }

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
        expect(harness.registrationTokens.current, isNull);
      });
    }

    testWidgets('new consent versions reload and ask for consent again', (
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

      verify(() => harness.legalDocuments.currentConsents(languageCode: 'en'))
          .called(2);
      expect(find.byType(RegistrationConsentsScreen), findsOneWidget);
      expect(find.byType(RegistrationProfileScreen), findsNothing);
      expect(
        tester.widget<DsCheckbox>(terms).selection,
        DsCheckboxSelection.unchecked,
      );
      expect(enabled(tester, continueButton), isFalse);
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

  group('registration accessibility', () {
    testWidgets(
      'RegistrationConsentsScreen meets the accessibility guidelines',
      (tester) async {
        await harness.pump(tester);

        await expectAccessibilityGuidelines(tester);
      },
    );

    testWidgets(
      'RegistrationConsentsScreen reflows at 200 % text on a phone width',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await harness.pump(tester);

        tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'RegistrationProfileScreen meets the accessibility guidelines',
      (tester) async {
        await harness.pump(tester);
        await toProfile(tester);

        await expectAccessibilityGuidelines(tester);
      },
    );

    testWidgets(
      'RegistrationProfileScreen reflows at 200 % text on a phone width',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await harness.pump(tester);
        await toProfile(tester);

        tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );
  });
}
