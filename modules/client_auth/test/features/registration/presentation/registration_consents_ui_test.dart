// Registration, step 1: the consents and the loading of the consent list on
// the real screen, bloc, use cases and repositories.
import 'package:brand/brand_config.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart' show SharedLocalizations;

import '../../../support/auth_ui_support.dart';
import '../../../support/registration_ui_support.dart';

void main() {
  SampleRegistrationDataSource server() => sl<SampleRegistrationDataSource>();

  group('what the first step shows', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      testWidgets('one unticked checkbox and one document link per consent, '
          'never a switch in ${locale.languageCode}', (tester) async {
        await openRegistration(tester, locale: locale);
        final l10n = await l10nOf(locale);
        expect(
          find.text(l10n.registrationConsentsHeadline(BrandConfig.appName)),
          findsOneWidget,
        );
        expect(find.text(l10n.registrationConsentsSummary), findsOneWidget);
        expect(checkboxes(), findsNWidgets(3));
        for (final consent in sl<SampleConsentCatalog>().consents) {
          expect(
            find.text(consent.titles[locale.languageCode] ?? ''),
            findsOneWidget,
            reason: consent.id,
          );
        }
        for (final box in [consentTerms(), consentPrivacy(), consentNews()]) {
          expect(selectionOf(tester, box), DsCheckboxSelection.unchecked);
        }
        expect(find.text(l10n.registrationConsentRequired), findsNWidgets(2));
        expect(find.text(l10n.registrationConsentOptional), findsOneWidget);
        expect(find.byType(DsSwitch), findsNothing);
        expect(find.byType(Switch), findsNothing);
        expect(
          find.widgetWithText(DsLink, l10n.registrationReadDocument),
          findsNWidgets(3),
        );
      });
    }

    testWidgets('the consents load in the interface language', (tester) async {
      await openRegistration(tester, locale: const Locale('ru'));
      final asked = sl<SampleLegalDocumentsDataSource>().askedLanguages;
      expect(asked, contains('ru'));
      expect(asked, isNot(contains('en')));
    });

    testWidgets('a catalog with other consents changes what is asked', (
      tester,
    ) async {
      await openRegistration(
        tester,
        beforeOpen: () => sl<SampleConsentCatalog>().consents = const [
          SampleConsent(
            id: 'house_rules',
            isRequired: true,
            titles: {'en': 'House rules'},
          ),
        ],
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(checkboxes(), findsOneWidget);
      expect(find.text('House rules'), findsOneWidget);
      await tapAndSettle(tester, consentTerms());
      expect(isEnabled(tester, registrationContinue(l10n)), isTrue);
    });

    testWidgets('nothing is sent to the account service before the person '
        'submits', (tester) async {
      await openRegistration(tester);
      expect(
        server().behavior.calls(SampleRegistrationDataSource.registerOp),
        0,
      );
    });
  });

  group('the consents', () {
    testWidgets('Continue stays disabled until every required consent is '
        'ticked, and the optional one alone does not enable it', (
      tester,
    ) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
      await tapAndSettle(tester, consentNews());
      expect(selectionOf(tester, consentNews()), DsCheckboxSelection.checked);
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
      await tapAndSettle(tester, consentTerms());
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
      await tapAndSettle(tester, consentPrivacy());
      expect(isEnabled(tester, registrationContinue(l10n)), isTrue);
      await tapAndSettle(tester, consentTerms());
      expect(isEnabled(tester, registrationContinue(l10n)), isFalse);
    });

    testWidgets('a tap on the disabled Continue goes nowhere', (tester) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tester.tap(registrationContinue(l10n), warnIfMissed: false);
      await settleClient(tester);
      expect(find.text(l10n.registrationProfileHeadline), findsNothing);
      expect(
        find.text(l10n.registrationConsentsHeadline(BrandConfig.appName)),
        findsOneWidget,
      );
    });

    testWidgets('an optional consent never blocks: with the required ones '
        'alone the flow goes on', (tester) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      await goToProfile(tester, l10n);
      expect(find.byType(DsTextField), findsOneWidget);
    });
  });

  group('the documents open in a sheet', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      for (final index in [0, 1, 2]) {
        testWidgets('link ${index + 1} opens its document in '
            '${locale.languageCode}', (tester) async {
          await openRegistration(tester, locale: locale);
          final l10n = await l10nOf(locale);
          final consent = sl<SampleConsentCatalog>().consents[index];
          await tapAndSettle(
            tester,
            find
                .widgetWithText(DsLink, l10n.registrationReadDocument)
                .at(index),
          );
          final code = locale.languageCode;
          expect(find.byType(DsBottomSheet<void>), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(DsBottomSheet<void>),
              matching: find.text(consent.titles[code] ?? ''),
            ),
            findsOneWidget,
          );
          expect(
            sl<SampleLegalDocumentTextDataSource>().askedIds,
            [consent.id],
          );
        });
      }
    }

    testWidgets('a text that cannot be loaded shows the error in the '
        'sheet', (tester) async {
      await openRegistration(tester);
      final l10n = await l10nOf(const Locale('en'));
      sl<SampleLegalDocumentTextDataSource>().behavior.failNextOffline(
        SampleLegalDocumentTextDataSource.getCurrentOp,
      );
      await tapAndSettle(
        tester,
        find.widgetWithText(DsLink, l10n.registrationReadDocument).first,
      );
      expect(find.byType(DsBottomSheet<void>), findsOneWidget);
      expect(
        sl<SampleLegalDocumentTextDataSource>().behavior.calls(
          SampleLegalDocumentTextDataSource.getCurrentOp,
        ),
        1,
      );
      final sharedL10n = await SharedLocalizations.delegate.load(
        const Locale('en'),
      );
      expect(
        find.descendant(
          of: find.byType(DsBottomSheet<void>),
          matching: find.text(sharedL10n.errorNoConnection),
        ),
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
      expect(
        server().behavior.calls(SampleRegistrationDataSource.registerOp),
        0,
      );
    });
  });

  group('loading the documents', () {
    testWidgets('while loading: a full-screen loading state and no '
        'consents', (tester) async {
      await createAuthEnvironment();
      holdRegistrationToken();
      sl<SampleLegalDocumentsDataSource>().behavior.hold(
        SampleLegalDocumentsDataSource.listConsentsOp,
      );
      await pumpClientRoutes(
        tester,
        routes: authUiRoutes,
        path: registrationPath,
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(find.text(l10n.registrationLoadingTitle), findsOneWidget);
      expect(checkboxes(), findsNothing);
      sl<SampleLegalDocumentsDataSource>().behavior.release(
        SampleLegalDocumentsDataSource.listConsentsOp,
      );
      await settleClient(tester);
      expect(find.text(l10n.registrationLoadingTitle), findsNothing);
      expect(checkboxes(), findsNWidgets(3));
    });

    for (final offline in [true, false]) {
      testWidgets('a ${offline ? 'offline' : 'server'} failure: the error '
          'state with Retry, no consents; Retry loads them', (tester) async {
        await createAuthEnvironment();
        holdRegistrationToken();
        offline
            ? sl<SampleLegalDocumentsDataSource>().behavior.failNextOffline(
                SampleLegalDocumentsDataSource.listConsentsOp,
              )
            : sl<SampleLegalDocumentsDataSource>().behavior.failNext(
                SampleLegalDocumentsDataSource.listConsentsOp,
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
        expect(checkboxes(), findsNWidgets(3));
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
        sl<SampleLegalDocumentsDataSource>().behavior.failNext(
          SampleLegalDocumentsDataSource.listConsentsOp,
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
          operation: SampleLegalDocumentsDataSource.listConsentsOp,
          sample: sl<SampleLegalDocumentsDataSource>().behavior,
          failWith: failure,
        );
        expect(
          checkboxes(),
          failure == null ? findsNWidgets(3) : findsNothing,
        );
      });
    }

    testWidgets('a list with no consent at all lets the flow go on', (
      tester,
    ) async {
      await openRegistration(
        tester,
        beforeOpen: () => sl<SampleConsentCatalog>().consents = const [],
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(checkboxes(), findsNothing);
      expect(isEnabled(tester, registrationContinue(l10n)), isTrue);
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
      expect(checkboxes(), findsNWidgets(3));
      await tapAndSettle(tester, consentNews());
    });

    testClientLayouts('the load error state', (tester, layout) async {
      await openRegistration(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
        beforeOpen: () =>
            sl<SampleLegalDocumentsDataSource>().behavior.failNextOffline(
              SampleLegalDocumentsDataSource.listConsentsOp,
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
        find.widgetWithText(DsLink, l10n.registrationReadDocument).first,
      );
      expect(find.byType(DsBottomSheet<void>), findsOneWidget);
    });
  });
}
