// Who sees what on Settings (BRQ-02 S4, BRQ-14 S1, BRQ-10 S2) on the real
// screen, bloc, use cases and repository; only the remote data source is a
// fake. The expectation matrix is written from the requirements.
import 'package:client_preferences/client_preferences.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/preferences_ui_support.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);
final _deletionPending = ClientViewer.deletionPending(
  dueOn: DateTime(2027, 1, 12),
);
const _deleted = ClientViewer.deleted();

Finder _row(String title) => find.widgetWithText(DsSettingsRow, title);

Finder _checkbox(String label) => find.widgetWithText(DsCheckbox, label);

Finder _action(String title) => find.widgetWithText(DsListAction, title);

/// BRQ-02 S4 and the spec of Story 102.5: settings belong to a signed-in
/// account. A guest never opens Settings (BRQ-14 viewers table: "Guest: open
/// settings" is forbidden; the tab wall is the app's) so the module shows
/// none of it. A phone that is not verified does not change what Settings
/// shows (BRQ-01: the phone check guards joining, not settings).
List<ShownWhen<ClientViewer>> _matrix(ClientPreferencesLocalizations l10n) {
  final signedIn = {_member, _unverifiedPhone};
  return [
    ShownWhen(
      'Language row',
      brq: 'BRQ-02 S4.1, R11; BRQ-14 S1.2',
      when: signedIn,
      finder: () => _row(l10n.languageTitle),
    ),
    ShownWhen(
      'Appearance row',
      brq: 'spec-102-5 (rows for language, appearance and notifications)',
      when: signedIn,
      finder: () => _row(l10n.appearanceTitle),
    ),
    ShownWhen(
      'Notifications row',
      brq: 'spec-102-5; BRQ-10 S1',
      when: signedIn,
      finder: () => _row(l10n.notificationsTitle),
    ),
    ShownWhen(
      'Non-personalized feed switch',
      brq: 'BRQ-02 S4.2',
      when: signedIn,
      finder: () => _row(l10n.settingsFeedTitle),
    ),
    ShownWhen(
      'Consents section title',
      brq: 'BRQ-02 S4.2',
      when: signedIn,
      finder: () => find.text(l10n.settingsConsentsTitle),
    ),
    ShownWhen(
      'C1 personal data checkbox',
      brq: 'BRQ-02 A7',
      when: signedIn,
      finder: () => _checkbox(l10n.settingsConsentPersonalDataLabel),
    ),
    ShownWhen(
      'C2 precise location checkbox',
      brq: 'BRQ-02 S4.2, R6',
      when: signedIn,
      finder: () => _checkbox(l10n.settingsConsentLocationLabel),
    ),
    ShownWhen(
      'C5 marketing checkbox',
      brq: 'BRQ-02 S4.2, A6; BRQ-10 S2, R3',
      when: signedIn,
      finder: () => _checkbox(l10n.settingsConsentMarketingLabel),
    ),
    ShownWhen(
      'Download my data row',
      brq: 'BRQ-02 S6',
      when: signedIn,
      finder: () => _row(l10n.settingsDownloadData),
    ),
    ShownWhen(
      'Blocked users row',
      brq: 'BRQ-11 S3.2',
      when: signedIn,
      finder: () => _row(l10n.settingsBlockedUsers),
    ),
    ShownWhen(
      'Report a problem row',
      brq: 'BRQ-11 S1 (a report about the app itself)',
      when: signedIn,
      finder: () => _row(l10n.settingsReportProblem),
    ),
    ShownWhen(
      'Delete account action',
      brq: 'BRQ-02 S5',
      when: signedIn,
      finder: () => _action(l10n.settingsDeleteAccount),
    ),
    ShownWhen(
      'Sign-in prompt instead of settings',
      brq: 'BRQ-14 viewers table; BRQ-01 S11 (the wall for guests)',
      when: {_guest},
      finder: () => find.byType(DsAnswerPage),
    ),
  ];
}

void main() {
  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      for (final viewer in const [_guest, _member, _unverifiedPhone]) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await pumpPreferences(tester, viewer, locale: locale);
          final l10n = await loadPreferencesL10n(locale);
          expectShownWhen(_matrix(l10n), viewer);
        });
      }
    }
  });

  group('a guest', () {
    testWidgets('sends no request and shows no personal content', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await pumpClientRoutes(
        tester,
        routes: preferencesTestRoutes,
        path: settingsPath,
        size: tallPhone,
      );
      final calls = FakeCallControl.instance;
      expect(calls.calls(FakeSettingsRemoteDataSource.getSettingsOp), 0);
      expect(calls.calls(FakeSettingsRemoteDataSource.getConsentsOp), 0);
      expect(calls.calls(FakeSettingsRemoteDataSource.updateSettingsOp), 0);
      expect(calls.calls(FakeSettingsRemoteDataSource.recordConsentOp), 0);
      expect(env.apiRequestsWithoutFake, isEmpty);
      expect(find.byType(DsCheckbox), findsNothing);
      expect(find.byType(DsSettingsRow), findsNothing);
    });

    testWidgets('is offered the sign-in wall and nothing else', (tester) async {
      final shell = await pumpPreferences(tester, _guest);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(find.text(l10n.settingsGuestTitle), findsOneWidget);
      await tester.tap(
        find.widgetWithText(DsButton, l10n.settingsGuestAction),
      );
      await settleClient(tester);
      expect(shell.authWallRequested, isTrue);
    });
  });

  group('an account that is going or gone', () {
    for (final viewer in [_deletionPending, _deleted]) {
      testWidgets('${viewer.label}: no consent or personal row, only Retry', (
        tester,
      ) async {
        await pumpPreferences(tester, viewer);
        final l10n = await loadPreferencesL10n(const Locale('en'));
        // The server revoked every session (BRQ-02 R7): it answers 401.
        expect(find.byType(DsCheckbox), findsNothing);
        expect(_row(l10n.settingsFeedTitle), findsNothing);
        expect(_row(l10n.settingsDownloadData), findsNothing);
        expect(_action(l10n.settingsDeleteAccount), findsNothing);
        expect(find.text(l10n.settingsErrorTitle), findsOneWidget);
      });
    }
  });

  group('where the rows lead', () {
    final leads = <(String, String Function(ClientPreferencesLocalizations))>[
      (ClientNotificationsPaths.settings, (l) => l.notificationsTitle),
      (ClientProfilePaths.dataExport, (l) => l.settingsDownloadData),
      (ClientSafetyPaths.blockedUsers, (l) => l.settingsBlockedUsers),
      (
        ClientSafetyPaths.reportOf(kind: ReportTargetKind.platform.name),
        (l) => l.settingsReportProblem,
      ),
    ];
    for (final (path, title) in leads) {
      testWidgets('the row opens $path', (tester) async {
        final shell = await pumpPreferences(tester, _member);
        final l10n = await loadPreferencesL10n(const Locale('en'));
        await tester.tap(_row(title(l10n)));
        await settleClient(tester);
        expect(shell.pushedPaths, [path]);
      });
    }

    testWidgets('Delete account opens the deletion flow', (tester) async {
      final shell = await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await tester.tap(_action(l10n.settingsDeleteAccount));
      await settleClient(tester);
      expect(shell.pushedPaths, [ClientProfilePaths.deleteAccountFor()]);
    });

    testWidgets('Language opens the language screen', (tester) async {
      final shell = await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await tester.tap(_row(l10n.languageTitle));
      await settleClient(tester);
      expect(shell.pushedPaths, [localePath]);
      expect(find.text(l10n.languageKazakhNative), findsOneWidget);
    });

    testWidgets('Appearance opens the appearance screen', (tester) async {
      final shell = await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await tester.tap(_row(l10n.appearanceTitle));
      await settleClient(tester);
      expect(shell.pushedPaths, [appearancePath]);
      expect(find.text(l10n.themeDark), findsOneWidget);
    });
  });

  group('Language row', () {
    testWidgets('names the language in use: system default at first', (
      tester,
    ) async {
      await pumpPreferences(tester, _member);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await startLocale(tester);
      expect(
        find.descendant(
          of: _row(l10n.languageTitle),
          matching: find.text(l10n.languageSystemDefault),
        ),
        findsOneWidget,
      );
    });
  });

  group('legal documents and the app version', () {
    testWidgets(
      'SKIPPED needs a legal-documents screen outside client_preferences '
      '(no such screen or path exists in the app): Settings has a Legal row '
      'for users (BRQ-14 S2.4, triggers "settings -> Legal")',
      skip: true,
      (tester) async {
        final shell = await pumpPreferences(tester, _member);
        final row = find.byKey(const Key('settings.legalDocuments'));
        expect(row, findsOneWidget);
        await tester.tap(row);
        await settleClient(tester);
        expect(shell.pushedPaths, hasLength(1));
      },
    );
  });

  group('rules of the texts', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      testWidgets(
        'no "checked", "safe" or "verified" in ${locale.languageCode}',
        (
          tester,
        ) async {
          await pumpPreferences(tester, _member, locale: locale);
          final forbidden = RegExp(
            r'проверен|безопасн|checked|verified|\bsafe\b',
            caseSensitive: false,
          );
          final texts = [
            for (final text in tester.widgetList<Text>(find.byType(Text)))
              text.data ?? '',
          ];
          expect(texts, isNotEmpty);
          expect(texts.where(forbidden.hasMatch), isEmpty);
        },
      );
    }
  });
}
