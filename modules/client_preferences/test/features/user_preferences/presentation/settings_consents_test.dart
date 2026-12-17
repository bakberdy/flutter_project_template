// The consents and the feed switch of Settings (BRQ-02 S4.2, R6, A6, A7;
// BRQ-10 S2, R3, A8, AC6, AC7): what each consent shows, what a change sends,
// what a failure leaves, the Dialog that guards the withdrawal of C1.
import 'package:client_preferences/client_preferences.dart';
import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../support/preferences_ui_support.dart';

const _member = ClientViewer.signedIn();

Finder _checkbox(String label) => find.widgetWithText(DsCheckbox, label);

Finder _feedRow(ClientPreferencesLocalizations l10n) =>
    find.widgetWithText(DsSettingsRow, l10n.settingsFeedTitle);

bool _checked(WidgetTester tester, Finder checkbox) =>
    tester.widget<DsCheckbox>(checkbox).selection ==
    DsCheckboxSelection.checked;

DsFieldAvailability _availability(WidgetTester tester, Finder checkbox) =>
    tester.widget<DsCheckbox>(checkbox).availability;

FakeSettingsRemoteDataSource get _server => sl<FakeSettingsRemoteDataSource>();

void main() {
  group('what the consents show', () {
    testWidgets('a new account: C1 given, C2 and C5 off (BRQ-10 AC6)', (
      tester,
    ) async {
      await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(
        _checked(tester, _checkbox(l10n.settingsConsentPersonalDataLabel)),
        isTrue,
      );
      expect(
        _checked(tester, _checkbox(l10n.settingsConsentLocationLabel)),
        isFalse,
      );
      expect(
        _checked(tester, _checkbox(l10n.settingsConsentMarketingLabel)),
        isFalse,
      );
    });

    testWidgets('granted consents show ticked', (tester) async {
      await pumpPreferences(
        tester,
        _member,
        seed: (server) => server.seed(location: true, marketing: true),
      );
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(
        _checked(tester, _checkbox(l10n.settingsConsentLocationLabel)),
        isTrue,
      );
      expect(
        _checked(tester, _checkbox(l10n.settingsConsentMarketingLabel)),
        isTrue,
      );
    });

    testWidgets('the marketing text names the weekly limit (BRQ-10 R3)', (
      tester,
    ) async {
      await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(
        find.text(l10n.settingsConsentMarketingDescription(2)),
        findsOneWidget,
      );
    });

    testWidgets(
      'consents are checkboxes and the only switch is the feed (R6)',
      (
        tester,
      ) async {
        await pumpPreferences(tester, _member);
        expect(find.byType(DsCheckbox), findsNWidgets(3));
        expect(find.byType(DsSwitch), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(DsCheckbox),
            matching: find.byType(DsSwitch),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('there is no analytics consent (BRQ-02 S4.2)', (tester) async {
      await pumpPreferences(tester, _member);
      expect(find.byType(DsCheckbox), findsNWidgets(3));
      expect(
        find.textContaining('analytics', findRichText: true),
        findsNothing,
      );
    });

    testWidgets('a marketing consent reset by a new text says so (BRQ-10 A8)', (
      tester,
    ) async {
      await pumpPreferences(
        tester,
        _member,
        seed: (server) => server.seed(marketingResetForTextChange: true),
      );
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(
        _checked(tester, _checkbox(l10n.settingsConsentMarketingLabel)),
        isFalse,
      );
      expect(
        find.textContaining(l10n.settingsConsentMarketingReset),
        findsOneWidget,
      );
    });

    testWidgets('without a reset there is no such explanation', (tester) async {
      await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(
        find.textContaining(l10n.settingsConsentMarketingReset),
        findsNothing,
      );
    });
  });

  group('changing a consent', () {
    for (final (label, type, documentType, version) in [
      (
        (ClientPreferencesLocalizations l) => l.settingsConsentLocationLabel,
        UserConsentType.c2,
        LegalDocumentType.consentC2Location,
        '1.0',
      ),
      (
        (ClientPreferencesLocalizations l) => l.settingsConsentMarketingLabel,
        UserConsentType.c5,
        LegalDocumentType.consentC5Marketing,
        '1.2',
      ),
    ]) {
      testWidgets(
        'ticking ${type.name} records it with the document in force (R6)',
        (
          tester,
        ) async {
          await pumpPreferences(tester, _member);
          final l10n = await loadPreferencesL10n(const Locale('en'));
          await tester.tap(_checkbox(label(l10n)));
          await settleClient(tester);
          final sent = _server.recordedConsents.single;
          expect(sent.consentType, type);
          expect(sent.granted, isTrue);
          expect(sent.method, UserConsentRequestMethod.settings);
          expect(sent.documents.single.documentType, documentType);
          expect(sent.documents.single.version, version);
          expect(_server.consent(type).granted, isTrue);
          expect(_server.consent(type).changedAt, isNotNull);
          expect(_checked(tester, _checkbox(label(l10n))), isTrue);
        },
      );

      testWidgets('unticking ${type.name} withdraws it (BRQ-02 A6)', (
        tester,
      ) async {
        await pumpPreferences(
          tester,
          _member,
          seed: (server) => server.seed(location: true, marketing: true),
        );
        final l10n = await loadPreferencesL10n(const Locale('en'));
        await tester.tap(_checkbox(label(l10n)));
        await settleClient(tester);
        final sent = _server.recordedConsents.single;
        expect(sent.consentType, type);
        expect(sent.granted, isFalse);
        expect(_server.consent(type).granted, isFalse);
        expect(_checked(tester, _checkbox(label(l10n))), isFalse);
        // The other consent is not touched.
        expect(
          _server
              .consent(
                type == UserConsentType.c2
                    ? UserConsentType.c5
                    : UserConsentType.c2,
              )
              .granted,
          isTrue,
        );
      });

      for (final failure in [
        (name: 'a server error', offline: false),
        (name: 'no connection', offline: true),
      ]) {
        testWidgets(
          '${type.name}: ${failure.name} keeps the old value and says why',
          (
            tester,
          ) async {
            await pumpPreferences(tester, _member);
            final l10n = await loadPreferencesL10n(const Locale('en'));
            if (failure.offline) {
              FakeCallControl.instance.failNextOffline(
                FakeSettingsRemoteDataSource.recordConsentOp,
              );
            } else {
              FakeCallControl.instance.failNext(
                FakeSettingsRemoteDataSource.recordConsentOp,
              );
            }
            await tester.tap(_checkbox(label(l10n)));
            await settleClient(tester);
            expect(_checked(tester, _checkbox(label(l10n))), isFalse);
            expect(_server.consent(type).granted, isFalse);
            expect(find.byType(SnackBar), findsOneWidget);
            // The control is usable again.
            expect(
              _availability(tester, _checkbox(label(l10n))),
              DsFieldAvailability.enabled,
            );
          },
        );
      }

      testWidgets(
        '${type.name}: while it saves the box is inert, nothing else spins',
        (
          tester,
        ) async {
          await pumpPreferences(tester, _member);
          final l10n = await loadPreferencesL10n(const Locale('en'));
          final calls = FakeCallControl.instance
            ..hold(FakeSettingsRemoteDataSource.recordConsentOp);
          await tester.tap(_checkbox(label(l10n)));
          await tester.pump(const Duration(milliseconds: 100));
          expect(
            _availability(tester, _checkbox(label(l10n))),
            DsFieldAvailability.disabled,
          );
          // A second tap sends no second request.
          await tester.tap(_checkbox(label(l10n)), warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 100));
          expect(calls.calls(FakeSettingsRemoteDataSource.recordConsentOp), 1);
          // Nothing else is inert and no separate progress shows.
          expect(findProgressWidgets(), findsNothing);
          expect(findLoadingActions(), findsNothing);
          expect(
            _availability(
              tester,
              _checkbox(l10n.settingsConsentPersonalDataLabel),
            ),
            DsFieldAvailability.enabled,
          );
          calls.release(FakeSettingsRemoteDataSource.recordConsentOp);
          await settleClient(tester);
          expect(
            _availability(tester, _checkbox(label(l10n))),
            DsFieldAvailability.enabled,
          );
          expect(_checked(tester, _checkbox(label(l10n))), isTrue);
          expect(calls.calls(FakeSettingsRemoteDataSource.recordConsentOp), 1);
        },
      );
    }

    testWidgets('C2 and C5 save independently', (tester) async {
      await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      final calls = FakeCallControl.instance
        ..hold(FakeSettingsRemoteDataSource.recordConsentOp);
      await tester.tap(_checkbox(l10n.settingsConsentLocationLabel));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(_checkbox(l10n.settingsConsentMarketingLabel));
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls.calls(FakeSettingsRemoteDataSource.recordConsentOp), 2);
      calls.release(FakeSettingsRemoteDataSource.recordConsentOp);
      await settleClient(tester);
      expect(_server.consent(UserConsentType.c2).granted, isTrue);
      expect(_server.consent(UserConsentType.c5).granted, isTrue);
    });
  });

  group('C1, the registration consent (BRQ-02 A7)', () {
    testWidgets(
      'unticking asks first, in a Dialog, and cancel changes nothing',
      (
        tester,
      ) async {
        final shell = await pumpPreferences(tester, _member);
        final l10n = await loadPreferencesL10n(const Locale('en'));
        await tester.tap(_checkbox(l10n.settingsConsentPersonalDataLabel));
        await settleClient(tester);
        expect(find.text(l10n.settingsWithdrawTitle), findsOneWidget);
        expect(find.text(l10n.settingsWithdrawMessage), findsOneWidget);
        await tester.tap(find.widgetWithText(DsButton, l10n.dismiss));
        await settleClient(tester);
        expect(find.text(l10n.settingsWithdrawTitle), findsNothing);
        expect(shell.pushedPaths, isEmpty);
        expect(
          _checked(tester, _checkbox(l10n.settingsConsentPersonalDataLabel)),
          isTrue,
        );
        expect(
          FakeCallControl.instance.calls(
            FakeSettingsRemoteDataSource.recordConsentOp,
          ),
          0,
        );
        expect(_server.recordedConsents, isEmpty);
      },
    );

    testWidgets(
      'Continue opens the deletion flow with the reason',
      (
        tester,
      ) async {
        final shell = await pumpPreferences(tester, _member);
        final l10n = await loadPreferencesL10n(const Locale('en'));
        await tester.tap(_checkbox(l10n.settingsConsentPersonalDataLabel));
        await settleClient(tester);
        await tester.tap(
          find.widgetWithText(DsButton, l10n.settingsWithdrawContinue),
        );
        await settleClient(tester);
        expect(shell.pushedPaths, [
          ClientProfilePaths.deleteAccountFor(
            reason: DeleteAccountReason.consentWithdrawn.name,
          ),
        ]);
        // The box stays ticked and no consent change is sent: the account is
        // deleted only after the user confirms in that flow.
        expect(
          _checked(tester, _checkbox(l10n.settingsConsentPersonalDataLabel)),
          isTrue,
        );
        expect(_server.recordedConsents, isEmpty);
      },
    );

    testWidgets(
      'a tap on C1 is never recorded through the settings',
      (
        tester,
      ) async {
        await pumpPreferences(tester, _member);
        final l10n = await loadPreferencesL10n(const Locale('en'));
        // Tapping the given consent only ever opens the withdrawal Dialog;
        // it is never recorded through the settings (the server refuses it).
        await tester.tap(_checkbox(l10n.settingsConsentPersonalDataLabel));
        await settleClient(tester);
        expect(_server.recordedConsents, isEmpty);
      },
    );
  });

  group('the non-personalized feed switch (BRQ-02 S4.2)', () {
    testWidgets(
      'on a new account the personalized feed is on, the switch off',
      (
        tester,
      ) async {
        await pumpPreferences(tester, _member);
        final l10n = await loadPreferencesL10n(const Locale('en'));
        expect(
          tester.widget<DsSettingsRow>(_feedRow(l10n)).selected,
          isFalse,
        );
      },
    );

    testWidgets('switching it on saves feed_mode and keeps it', (tester) async {
      await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await tester.tap(_feedRow(l10n));
      await settleClient(tester);
      expect(_server.feedMode, UserFeedMode.nonPersonalized);
      expect(
        _server.settingsUpdates.single.feedMode,
        UserFeedMode.nonPersonalized,
      );
      expect(tester.widget<DsSettingsRow>(_feedRow(l10n)).selected, isTrue);
    });

    testWidgets(
      'a seeded non-personalized feed shows the switch on and can go back',
      (
        tester,
      ) async {
        await pumpPreferences(
          tester,
          _member,
          seed: (server) => server.seed(feedPersonalized: false),
        );
        final l10n = await loadPreferencesL10n(const Locale('en'));
        expect(
          tester.widget<DsSettingsRow>(_feedRow(l10n)).selected,
          isTrue,
        );
        await tester.tap(_feedRow(l10n));
        await settleClient(tester);
        expect(_server.feedMode, UserFeedMode.personalized);
      },
    );

    testWidgets('a failed save keeps the switch as it was and says why', (
      tester,
    ) async {
      await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      FakeCallControl.instance.failNext(
        FakeSettingsRemoteDataSource.updateSettingsOp,
      );
      await tester.tap(_feedRow(l10n));
      await settleClient(tester);
      expect(tester.widget<DsSettingsRow>(_feedRow(l10n)).selected, isFalse);
      expect(_server.feedMode, UserFeedMode.personalized);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('loading', () {
    for (final failWith in <({int statusCode, String errorCode})?>[
      null,
      acceptedFailure,
    ]) {
      final outcome = failWith == null ? 'succeeds' : 'fails';
      testWidgets('the feed switch row: a save that $outcome', (tester) async {
        await pumpPreferences(tester, _member);
        final l10n = await loadPreferencesL10n(const Locale('en'));
        await expectActionLoadsOnItsButton(
          tester,
          button: _feedRow(l10n),
          operation: FakeSettingsRemoteDataSource.updateSettingsOp,
          failWith: failWith,
        );
      });

      testWidgets('Retry of the load state: a retry that $outcome', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: _member);
        addTearDown(env.dispose);
        FakeCallControl.instance.failNext(
          FakeSettingsRemoteDataSource.getSettingsOp,
        );
        await pumpClientRoutes(
          tester,
          routes: preferencesTestRoutes,
          path: settingsPath,
          size: tallPhone,
        );
        final l10n = await loadPreferencesL10n(const Locale('en'));
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(DsButton, l10n.settingsRetry),
          operation: FakeSettingsRemoteDataSource.getSettingsOp,
          failWith: failWith,
        );
      });
    }
  });

  group('screen states', () {
    testWidgets('first load shows the loading state, then the content', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.hold(FakeSettingsRemoteDataSource.getConsentsOp);
      await pumpClientRoutes(
        tester,
        routes: preferencesTestRoutes,
        path: settingsPath,
        size: tallPhone,
      );
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(find.text(l10n.settingsLoadingTitle), findsOneWidget);
      expect(find.byType(DsCheckbox), findsNothing);
      FakeCallControl.instance.release(
        FakeSettingsRemoteDataSource.getConsentsOp,
      );
      await settleClient(tester);
      expect(find.byType(DsCheckbox), findsNWidgets(3));
      expect(find.text(l10n.settingsLoadingTitle), findsNothing);
    });

    testWidgets('offline: the offline state with Retry, no consents', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNextOffline(
        FakeSettingsRemoteDataSource.getSettingsOp,
      );
      await pumpClientRoutes(
        tester,
        routes: preferencesTestRoutes,
        path: settingsPath,
        size: tallPhone,
      );
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(find.text(l10n.settingsOfflineTitle), findsOneWidget);
      expect(find.byType(DsCheckbox), findsNothing);
      await tester.tap(find.widgetWithText(DsButton, l10n.settingsRetry));
      await settleClient(tester);
      expect(find.byType(DsCheckbox), findsNWidgets(3));
    });

    testWidgets('a server error: the error state with Retry, no consents', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(
        FakeSettingsRemoteDataSource.getConsentsOp,
      );
      await pumpClientRoutes(
        tester,
        routes: preferencesTestRoutes,
        path: settingsPath,
        size: tallPhone,
      );
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(find.text(l10n.settingsErrorTitle), findsOneWidget);
      expect(find.byType(DsCheckbox), findsNothing);
    });
  });

  group('in Russian', () {
    testWidgets('the consents and the Dialog use the Russian texts', (
      tester,
    ) async {
      await pumpPreferences(tester, _member, locale: const Locale('ru'));
      final l10n = await loadPreferencesL10n(const Locale('ru'));
      expect(_checkbox(l10n.settingsConsentLocationLabel), findsOneWidget);
      expect(
        find.text(l10n.settingsConsentMarketingDescription(2)),
        findsOneWidget,
      );
      await tester.tap(_checkbox(l10n.settingsConsentPersonalDataLabel));
      await settleClient(tester);
      expect(find.text(l10n.settingsWithdrawTitle), findsOneWidget);
    });
  });
}
