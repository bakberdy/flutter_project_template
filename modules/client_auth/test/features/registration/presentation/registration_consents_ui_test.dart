// Registration, step 1: the agreement, the consents and the loading of the
// documents and catalogs (BRQ-01 S5.1-S5.2, R9, A13, AC9, AC19; Story
// 101.3 D3, D4) on the real screen, bloc, use cases and repositories.
import 'package:brand/brand_config.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/registration/data/api/registration_api.dart'
    show LegalDocumentType;
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_ui_support.dart';
import '../../../support/registration_ui_support.dart';

/// The four documents of the registration: the link, the wire type.
List<({String link, String type})> _documents(ClientAuthLocalizations l10n) => [
  (link: l10n.registrationTermsLink, type: 'terms_of_service'),
  (link: l10n.registrationPrivacyLink, type: 'privacy_policy'),
  (link: l10n.registrationPersonalDataLink, type: 'personal_data_consent'),
  (link: l10n.registrationMarketingLink, type: 'consent_c5_marketing'),
];

void main() {
  FakeRegistrationRemoteDataSource server() =>
      sl<FakeRegistrationRemoteDataSource>();

  group('what the first step shows', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('two unticked checkboxes, the summary and the four '
          'document links, never a switch (R9, AC19) in '
          '${locale.languageCode}', (tester) async {
        await openRegistration(tester, locale: locale);
        final l10n = await l10nOf(locale);
        expect(
          find.text(l10n.registrationConsentsHeadline(BrandConfig.appName)),
          findsOneWidget,
        );
        expect(find.text(l10n.registrationConsentsSummary), findsOneWidget);
        expect(checkboxes(), findsNWidgets(2));
        expect(
          selectionOf(tester, consentC1()),
          DsCheckboxSelection.unchecked,
        );
        expect(
          selectionOf(tester, consentC5()),
          DsCheckboxSelection.unchecked,
        );
        expect(find.text(l10n.registrationC1Label), findsOneWidget);
        expect(
          find.text(l10n.registrationC5Label(BrandConfig.appName)),
          findsOneWidget,
        );
        expect(find.byType(DsSwitch), findsNothing);
        expect(find.byType(Switch), findsNothing);
        for (final document in _documents(l10n)) {
          expect(
            find.widgetWithText(DsLink, document.link),
            findsOneWidget,
            reason: document.link,
          );
        }
        // No analytics consent: product analytics is anonymous (BRQ-14 R10).
        expect(
          find.textContaining(
            RegExp('analytic|аналитик', caseSensitive: false),
          ),
          findsNothing,
        );
      });
    }

    testWidgets('the documents load in the interface language', (tester) async {
      await openRegistration(tester, locale: const Locale('ru'));
      final asked = sl<FakeLegalDocumentsRemoteDataSource>().askedLanguages;
      expect(asked, contains('ru'));
      expect(asked, isNot(contains('en')));
    });

    testWidgets('nothing is requested from the account services before the '
        'person submits', (tester) async {
      await openRegistration(tester);
      expect(server().attempts, isEmpty);
    });
  });

  group('the consents (R9, A13, AC9)', () {
    testWidgets('C1 is required: Continue is disabled until it is ticked, '
        'and C5 alone does not enable it', (tester) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
      await tapAndSettle(tester, consentC5());
      expect(selectionOf(tester, consentC5()), DsCheckboxSelection.checked);
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
      await tapAndSettle(tester, consentC1());
      expect(isEnabled(tester, registrationContinue(l10n)), isTrue);
      await tapAndSettle(tester, consentC1());
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
    });

    testWidgets('a tap on the disabled Continue goes nowhere', (tester) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tester.tap(registrationContinue(l10n), warnIfMissed: false);
      await settleClient(tester);
      expect(find.text(l10n.registrationBirthDateHeadline), findsNothing);
      expect(
        find.text(l10n.registrationConsentsHeadline(BrandConfig.appName)),
        findsOneWidget,
      );
    });

    testWidgets('C5 never blocks: with C1 alone the flow goes on', (
      tester,
    ) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      await goToBirthDate(tester, l10n);
      expect(find.byType(DsDateField), findsOneWidget);
    });
  });

  group('the documents open in a sheet (S5.1)', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final index in [0, 1, 2, 3]) {
        testWidgets('link ${index + 1} opens its document in '
            '${locale.languageCode}', (tester) async {
          await openRegistration(tester, locale: locale);
          final l10n = await l10nOf(locale);
          final document = _documents(l10n)[index];
          await tapAndSettle(
            tester,
            find.widgetWithText(DsLink, document.link),
          );
          final code = locale.languageCode;
          expect(find.byType(DsBottomSheet<void>), findsOneWidget);
          expect(
            find.text(
              FakeLegalDocumentTextRemoteDataSource.titleOf(
                document.type,
                code,
              ),
            ),
            findsOneWidget,
          );
          expect(
            find.textContaining(
              FakeLegalDocumentTextRemoteDataSource.bodyOf(document.type, code),
            ),
            findsOneWidget,
          );
        });
      }
    }

    testWidgets('a text that cannot be loaded keeps the local summary', (
      tester,
    ) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      FakeCallControl.instance.failNextOffline(
        FakeLegalDocumentTextRemoteDataSource.listCurrentOp,
      );
      await tapAndSettle(
        tester,
        find.widgetWithText(DsLink, l10n.registrationTermsLink),
      );
      expect(
        find.text(l10n.registrationTermsSummary(BrandConfig.appName)),
        findsOneWidget,
      );
    });
  });

  group('leaving', () {
    testWidgets('Back closes the registration and sends nothing', (
      tester,
    ) async {
      await openRegistration(tester);
      await tapAndSettle(tester, await appBarBackButton(const Locale('en')));
      expect(checkboxes(), findsNothing);
      expect(server().attempts, isEmpty);
    });
  });

  group('loading the documents and the catalogs', () {
    testWidgets('while loading: a full-screen loading state and no '
        'consents', (tester) async {
      await createAuthEnvironment();
      holdRegistrationToken();
      FakeCallControl.instance.hold(
        FakeLegalDocumentsRemoteDataSource.listCurrentOp,
      );
      await pumpClientRoutes(
        tester,
        routes: authUiRoutes,
        path: registrationPath,
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(find.text(l10n.registrationLoadingTitle), findsOneWidget);
      expect(checkboxes(), findsNothing);
      FakeCallControl.instance.release(
        FakeLegalDocumentsRemoteDataSource.listCurrentOp,
      );
      await settleClient(tester);
      expect(find.text(l10n.registrationLoadingTitle), findsNothing);
      expect(checkboxes(), findsNWidgets(2));
    });

    for (final offline in [true, false]) {
      testWidgets('a ${offline ? 'offline' : 'server'} failure: the error '
          'state with Retry, no consents; Retry loads them', (tester) async {
        await createAuthEnvironment();
        holdRegistrationToken();
        offline
            ? FakeCallControl.instance.failNextOffline(
                FakeLegalDocumentsRemoteDataSource.listCurrentOp,
              )
            : FakeCallControl.instance.failNext(
                FakeLegalDocumentsRemoteDataSource.listCurrentOp,
              );
        await pumpClientRoutes(
          tester,
          routes: authUiRoutes,
          path: registrationPath,
        );
        final l10n = await l10nOf(const Locale('en'));
        expect(find.text(l10n.registrationLoadErrorTitle), findsOneWidget);
        expect(checkboxes(), findsNothing);
        await tapAndSettle(tester, buttonLabelled(l10n.registrationRetry));
        expect(checkboxes(), findsNWidgets(2));
      });
    }

    for (final failure in [
      null,
      (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    ]) {
      testWidgets('Retry loads on its own button: '
          '${failure == null ? 'success' : 'failure'}', (tester) async {
        await createAuthEnvironment();
        holdRegistrationToken();
        FakeCallControl.instance.failNext(
          FakeLegalDocumentsRemoteDataSource.listCurrentOp,
        );
        await pumpClientRoutes(
          tester,
          routes: authUiRoutes,
          path: registrationPath,
        );
        final l10n = await l10nOf(const Locale('en'));
        await expectActionLoadsOnItsButton(
          tester,
          button: buttonLabelled(l10n.registrationRetry),
          operation: FakeLegalDocumentsRemoteDataSource.listCurrentOp,
          failWith: failure,
        );
        expect(
          checkboxes(),
          failure == null ? findsNWidgets(2) : findsNothing,
        );
      });
    }

    testWidgets('a server with no current version of a required document '
        'cannot start a registration', (tester) async {
      await createAuthEnvironment();
      holdRegistrationToken();
      sl<FakeLegalDocumentsRemoteDataSource>().served.remove(
        LegalDocumentType.termsOfService,
      );
      await pumpClientRoutes(
        tester,
        routes: authUiRoutes,
        path: registrationPath,
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(find.text(l10n.registrationLoadErrorTitle), findsOneWidget);
      expect(checkboxes(), findsNothing);
    });

    testWidgets('a catalog that fails stops the registration the same way', (
      tester,
    ) async {
      await createAuthEnvironment();
      holdRegistrationToken();
      FakeCallControl.instance.failNextOffline(
        FakeCatalogRemoteDataSource.citiesOp,
      );
      await pumpClientRoutes(
        tester,
        routes: authUiRoutes,
        path: registrationPath,
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(find.text(l10n.registrationLoadErrorTitle), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('the first step', (tester, layout) async {
      await openRegistration(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
      );
      expect(checkboxes(), findsNWidgets(2));
      await tapAndSettle(tester, consentC5());
    });

    testClientLayouts('the load error state', (tester, layout) async {
      await openRegistration(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
        beforeOpen: () => FakeCallControl.instance.failNextOffline(
          FakeLegalDocumentsRemoteDataSource.listCurrentOp,
        ),
      );
      final l10n = await l10nOf(layout.locale);
      expect(find.text(l10n.registrationLoadErrorTitle), findsOneWidget);
    });

    testClientLayouts('a document sheet', (tester, layout) async {
      await openRegistration(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
      );
      final l10n = await l10nOf(layout.locale);
      await tapAndSettle(
        tester,
        find.widgetWithText(DsLink, l10n.registrationTermsLink),
      );
      expect(find.byType(DsBottomSheet<void>), findsOneWidget);
    });
  });
}
