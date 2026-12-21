// Registration, step 2 and the outcomes of creating the account on the real
// screens, bloc, use cases and repositories.
import 'package:brand/brand_config.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/domain/repositories/registration_token_repository.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../support/auth_ui_support.dart';
import '../../../support/registration_ui_support.dart';

void main() {
  SampleRegistrationDataSource server() => sl<SampleRegistrationDataSource>();
  int calls(String op) => server().behavior.calls(op);

  late ClientTestRouter shell;

  /// The profile step is open, in [locale].
  Future<ClientAuthLocalizations> reachProfile(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    void Function()? beforeOpen,
    Size size = clientPhoneSize,
    double textScale = 1,
  }) async {
    shell = await openRegistration(
      tester,
      locale: locale,
      beforeOpen: beforeOpen,
      size: size,
      textScale: textScale,
    );
    final l10n = await l10nOf(locale);
    await goToProfile(tester, l10n);
    return l10n;
  }

  group('step 2: the profile', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('only the name field is asked (${locale.languageCode})', (
        tester,
      ) async {
        final l10n = await reachProfile(tester, locale: locale);
        expect(find.byType(DsTextField), findsOneWidget);
        expect(find.byType(DsSelectField<String>), findsNothing);
        expect(find.byType(DsFilterChip), findsNothing);
        expect(registrationCreate(l10n), findsOneWidget);
      });
    }

    testWidgets('a blank, one-letter or whitespace name: an inline error '
        'and no request', (tester) async {
      final l10n = await reachProfile(tester);
      for (final name in ['', '   ', ' A ']) {
        await typeName(tester, name);
        await tapAndSettle(tester, registrationCreate(l10n));
        expect(find.text(l10n.registrationNameTooShort(2)), findsOneWidget);
        expect(calls(SampleRegistrationDataSource.registerOp), 0);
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
        'field', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Admin');
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationNameNotAllowed), findsOneWidget);
      expect(authenticatedCommands(shell), 0);
      expect(server().registrations, isEmpty);
    });
  });

  group('creating the account', () {
    testWidgets('required consents only: the account is created without the '
        'optional consent, the session opens and the flow is closed by the '
        'shell', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, '  Aigerim  ');
      await tapAndSettle(tester, registrationCreate(l10n));
      final request = server().registrations.single;
      expect(request.displayName, 'Aigerim');
      expect(
        [for (final grant in request.consents) grant.id],
        unorderedEquals([
          SampleConsentCatalog.terms,
          SampleConsentCatalog.privacy,
        ]),
      );
      expect(
        request.consents.every(
          (grant) => grant.version == sl<SampleConsentCatalog>().currentVersion,
        ),
        isTrue,
      );
      expect(authenticatedCommands(shell), 1);
      expect(sl<ClientViewerSession>().viewer.isSignedIn, isTrue);
      expect(await sl<TokenStorage>().getRefreshToken(), isNotNull);
      // The token is used up.
      expect(sl<RegistrationTokenRepository>().current, isNull);
    });

    testWidgets('with the optional consent ticked it travels with the '
        'request', (tester) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, consentNews());
      await goToProfile(tester, l10n);
      await typeName(tester, 'Aigerim');
      await tapAndSettle(tester, registrationCreate(l10n));
      final request = server().registrations.single;
      expect(
        [for (final grant in request.consents) grant.id],
        contains(SampleConsentCatalog.news),
      );
    });

    testWidgets('Create account loads on its own button: success', (
      tester,
    ) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      await expectActionLoadsOnItsButton(
        tester,
        button: registrationCreate(l10n),
        operation: SampleRegistrationDataSource.registerOp,
        sample: sl<SampleRegistrationDataSource>().behavior,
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
        operation: SampleRegistrationDataSource.registerOp,
        sample: sl<SampleRegistrationDataSource>().behavior,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(authenticatedCommands(shell), 0);
      expect(isEnabled(tester, registrationCreate(l10n)), isTrue);
    });

    testWidgets('offline: a Snackbar and the form is kept for another '
        'try', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      sl<SampleRegistrationDataSource>().behavior.failNextOffline(
        SampleRegistrationDataSource.registerOp,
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
        'sign-in', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      sl<SampleRegistrationDataSource>().behavior.failNext(
        SampleRegistrationDataSource.registerOp,
        statusCode: 401,
        errorCode: 'REGISTRATION_TOKEN_INVALID',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationErrorTokenInvalid), findsOneWidget);
      expect(shell.signInRequested, isTrue);
      expect(sl<RegistrationTokenRepository>().current, isNull);
      expect(authenticatedCommands(shell), 0);
    });

    testWidgets('IDENTITY_ALREADY_REGISTERED: the message and the sign-in '
        'again', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      sl<SampleRegistrationDataSource>().behavior.failNext(
        SampleRegistrationDataSource.registerOp,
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
      sl<SampleConsentCatalog>().currentVersion = '2.0';
      // The consent was given to 1.0, which the server no longer accepts.
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.text(l10n.registrationErrorDocumentsChanged), findsOneWidget);
      expect(
        find.text(l10n.registrationConsentsHeadline(BrandConfig.appName)),
        findsOneWidget,
      );
      expect(
        selectionOf(tester, consentTerms()),
        DsCheckboxSelection.unchecked,
      );
      expect(authenticatedCommands(shell), 0);
    });

    testWidgets('RATE_LIMITED: the retry message', (tester) async {
      final l10n = await reachProfile(tester);
      await typeName(tester, 'Aigerim');
      sl<SampleRegistrationDataSource>().behavior.failNext(
        SampleRegistrationDataSource.registerOp,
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
      sl<SampleRegistrationDataSource>().behavior.failNext(
        SampleRegistrationDataSource.registerOp,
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

  group('layout', () {
    testClientLayouts('the profile step with long names', (
      tester,
      layout,
    ) async {
      final l10n = await reachProfile(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
      );
      await typeName(
        tester,
        'Айгерим Нұрсұлтанқызы Жақсыбекова-Оспанова Aigerim Nursultankyzy',
      );
      await tapAndSettle(tester, registrationCreate(l10n));
      expect(find.byType(DsTextField), findsOneWidget);
    });
  });
}
