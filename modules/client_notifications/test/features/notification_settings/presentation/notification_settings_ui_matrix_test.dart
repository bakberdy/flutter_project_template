// The worked example of `packages/client_test_support`: copy this file to
// start a UI matrix test. It shows the viewer set on the fake environment,
// a `ShownWhen` matrix, the loading-button rule, an offline state and the
// layout matrix, on the real screen with the real bloc, use cases and
// repository (only the remote data source is a fake).
import 'package:client_notifications/client_notifications.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/helpers/notification_type_label.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;
import 'package:shared/shared.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);

/// The server answers the settings of the signed-in account only (a guest
/// gets 401, as the fake plays it): so the list is for a signed-in viewer
/// and a guest sees the load-failed state.
final _matrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the settings list',
    brq: 'BRQ-10 R1, S2 (per-account notification settings)',
    when: {_member, _unverifiedPhone},
    finder: () => find.byType(DsListView),
  ),
  ShownWhen(
    'the load-failed state with Retry',
    brq: 'BRQ-10 R1 (nothing to show without an account)',
    when: {_guest},
    finder: () => find.byType(DsStateView),
  ),
];

Finder _retryButton() => find.descendant(
  of: find.byType(DsStateView),
  matching: find.byType(DsButton),
);

late ClientNotificationsLocalizations _en;

Future<ClientNotificationsLocalizations> _l10n(String language) =>
    ClientNotificationsLocalizations.delegate.load(Locale(language));

/// Scrolls the settings list until [target] is built.
Future<void> _scrollTo(WidgetTester tester, Finder target) =>
    tester.scrollUntilVisible(
      target,
      300,
      scrollable: find.byType(Scrollable).first,
    );

typedef _R1Type = ({String code, String key, bool canDisable, String brq});

/// The types of BRQ-10 R1 in order, with "Can be turned off".
const List<_R1Type> _r1Types = [
  (code: 'N1', key: 'join_request_received', canDisable: true, brq: 'R1 N1'),
  (code: 'N2', key: 'join_request_decided', canDisable: true, brq: 'R1 N2'),
  (code: 'N3', key: 'waitlist_promoted', canDisable: false, brq: 'R1 N3, 4.2'),
  (code: 'N4', key: 'event_changed', canDisable: false, brq: 'R1 N4, AC1'),
  (code: 'N5', key: 'event_cancelled', canDisable: false, brq: 'R1 N5, 4.2'),
  (code: 'N6', key: 'reminder_24h', canDisable: true, brq: 'R1 N6'),
  (code: 'N7', key: 'reminder_2h', canDisable: true, brq: 'R1 N7'),
  (code: 'N8', key: 'event_review_status', canDisable: false, brq: 'R1 N8'),
  (code: 'N9', key: 'chat_message', canDisable: true, brq: 'R1 N9, AC2'),
  (code: 'N10', key: 'case_update', canDisable: false, brq: 'R1 N10'),
  (code: 'N11', key: 'decision_applied', canDisable: false, brq: 'R1 N11'),
  (code: 'N12', key: 'event_invitation', canDisable: true, brq: 'R1 N12'),
  (code: 'N13', key: 'account_security', canDisable: false, brq: 'R1 N13'),
  (code: 'N14', key: 'data_export', canDisable: false, brq: 'R1 N14'),
  (code: 'N15', key: 'check_off_reminder', canDisable: true, brq: 'R1 N15, R9'),
];

/// N9 starts off (the fake server's typical account); the rest are on.
bool _seedEnabled(String key) => key != 'chat_message';

List<FakeNotificationSetting> _allTypes([List<_R1Type>? only]) => [
  for (final type in only ?? _r1Types)
    (
      type: type.key,
      enabled: _seedEnabled(type.key),
      canDisable: type.canDisable,
    ),
];

Future<ClientTestRouter> _startWithAllTypes(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  List<_R1Type>? only,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: _member);
  addTearDown(env.dispose);
  sl<FakeNotificationSettingsRemoteDataSource>().seed(_allTypes(only));
  return pumpClientRoutes(
    tester,
    routes: clientNotificationsRoutes,
    path: ClientNotificationsPaths.settings,
    locale: locale,
  );
}

void main() {
  setUpAll(() async => _en = await _l10n('en'));

  Future<ClientTestRouter> pump(
    WidgetTester tester,
    ClientViewer viewer, {
    Locale locale = const Locale('en'),
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    return pumpClientRoutes(
      tester,
      routes: clientNotificationsRoutes,
      path: ClientNotificationsPaths.settings,
      locale: locale,
    );
  }

  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in const [_guest, _member, _unverifiedPhone]) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await pump(tester, viewer, locale: locale);
          expectShownWhen(_matrix, viewer);
        });
      }
    }
  });

  group('load failures', () {
    testWidgets('offline shows the load-failed state and no settings', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNextOffline(
        FakeNotificationSettingsRemoteDataSource.getOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
      );
      final l10n = await ClientNotificationsLocalizations.delegate.load(
        const Locale('en'),
      );
      expect(find.text(l10n.notificationsLoadFailedTitle), findsOneWidget);
      expect(find.byType(DsListView), findsNothing);
      expect(
        FakeCallControl.instance.calls(
          FakeNotificationSettingsRemoteDataSource.getOp,
        ),
        1,
      );
    });
  });

  group('loading shows on the Retry button alone', () {
    testWidgets('a retry that succeeds', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(
        FakeNotificationSettingsRemoteDataSource.getOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _retryButton(),
        operation: FakeNotificationSettingsRemoteDataSource.getOp,
      );
      expect(find.byType(DsListView), findsOneWidget);
    });

    testWidgets('a retry that fails again', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(
        FakeNotificationSettingsRemoteDataSource.getOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _retryButton(),
        operation: FakeNotificationSettingsRemoteDataSource.getOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(DsStateView), findsOneWidget);
    });
  });

  group('every type of BRQ-10 R1 and its switch', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final type in _r1Types) {
        testWidgets(
          '${type.code} ${type.key} in ${locale.languageCode}: '
          '${type.canDisable ? 'a switch' : 'always on, no switch'}',
          (tester) async {
            await _startWithAllTypes(tester, locale: locale);
            final l10n = await _l10n(locale.languageCode);
            final label = notificationTypeLabel(
              l10n,
              NotificationKind.fromKey(type.key),
            );
            final row = find.widgetWithText(DsSettingsRow, label);
            expect(row, findsOneWidget, reason: type.code);
            final widget = tester.widget<DsSettingsRow>(row);
            if (type.canDisable) {
              expect(widget.accessory, DsSettingsAccessory.toggle);
              expect(
                find.descendant(of: row, matching: find.byType(DsSwitch)),
                findsOneWidget,
              );
              expect(widget.selected, _seedEnabled(type.key));
            } else {
              expect(widget.accessory, DsSettingsAccessory.none);
              expect(
                find.descendant(of: row, matching: find.byType(DsSwitch)),
                findsNothing,
                reason: '${type.code} has no off switch (${type.brq})',
              );
              expect(widget.value, l10n.notificationSettingsAlwaysOn);
              expect(widget.onTap, isNull);
            }
          },
        );
      }
    }

    testWidgets('a switch for every optional type and for nothing else', (
      tester,
    ) async {
      await _startWithAllTypes(tester);
      expect(
        find.byType(DsSwitch),
        findsNWidgets(_r1Types.where((t) => t.canDisable).length),
      );
    });

    testWidgets('the groups carry the "You choose" and "Always on" headers', (
      tester,
    ) async {
      await _startWithAllTypes(tester);
      expect(find.text(_en.notificationSettingsOptionalHeader), findsOneWidget);
      expect(find.text(_en.notificationSettingsLockedHeader), findsOneWidget);
    });

    testWidgets('no mandatory type: no "You choose"-only noise, no Always on', (
      tester,
    ) async {
      await _startWithAllTypes(
        tester,
        only: _r1Types.where((t) => t.canDisable).toList(),
      );
      expect(find.text(_en.notificationSettingsLockedHeader), findsNothing);
      expect(find.text(_en.notificationSettingsOptionalHeader), findsOneWidget);
    });
  });

  group('turning a type off and on (A2, AC2)', () {
    Finder row(String key) => find.widgetWithText(
      DsSettingsRow,
      notificationTypeLabel(_en, NotificationKind.fromKey(key)),
    );

    testWidgets('a tap saves the change and the row follows', (tester) async {
      await _startWithAllTypes(tester);
      await tester.tap(row('chat_message'));
      await settleClient(tester);
      final server = sl<FakeNotificationSettingsRemoteDataSource>();
      expect(
        server.settings.firstWhere((s) => s.type == 'chat_message').enabled,
        isTrue,
      );
      expect(
        tester.widget<DsSettingsRow>(row('chat_message')).selected,
        isTrue,
      );
      await tester.tap(row('reminder_24h'));
      await settleClient(tester);
      expect(
        server.settings.firstWhere((s) => s.type == 'reminder_24h').enabled,
        isFalse,
      );
      expect(
        tester.widget<DsSettingsRow>(row('reminder_24h')).selected,
        isFalse,
      );
      expect(
        FakeCallControl.instance.calls(
          FakeNotificationSettingsRemoteDataSource.updateOp,
        ),
        2,
      );
    });

    testWidgets('a mandatory row sends nothing when tapped', (tester) async {
      await _startWithAllTypes(tester);
      await tester.tap(row('event_changed'), warnIfMissed: false);
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(
          FakeNotificationSettingsRemoteDataSource.updateOp,
        ),
        0,
      );
    });

    testWidgets('a failed save keeps the old value and says so', (
      tester,
    ) async {
      await _startWithAllTypes(tester);
      FakeCallControl.instance.failNext(
        FakeNotificationSettingsRemoteDataSource.updateOp,
      );
      await tester.tap(row('reminder_24h'));
      await settleClient(tester);
      expect(
        tester.widget<DsSettingsRow>(row('reminder_24h')).selected,
        isTrue,
      );
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(_en.notificationSettingsSaveFailed), findsOneWidget);
    });

    testWidgets('the row saves with its own loading state and succeeds', (
      tester,
    ) async {
      await _startWithAllTypes(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: row('reminder_24h'),
        operation: FakeNotificationSettingsRemoteDataSource.updateOp,
      );
      expect(
        tester.widget<DsSettingsRow>(row('reminder_24h')).selected,
        isFalse,
      );
    });

    testWidgets('the row saves with its own loading state and fails', (
      tester,
    ) async {
      await _startWithAllTypes(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: row('reminder_24h'),
        operation: FakeNotificationSettingsRemoteDataSource.updateOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(
        tester.widget<DsSettingsRow>(row('reminder_24h')).selected,
        isTrue,
      );
    });
  });

  group('consent C5 "Recommendations and news" (S2, R3, A8, AC6, AC7)', () {
    Finder checkbox() => find.byType(DsCheckbox);

    Future<FakeMarketingConsentStore> startWithConsent(
      WidgetTester tester, {
      bool granted = false,
      bool reset = false,
      Locale locale = const Locale('en'),
    }) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      final store = await installFakeMarketingConsent(
        sl,
        granted: granted,
        resetForNewText: reset,
      );
      await pumpClientRoutes(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
        locale: locale,
      );
      await _scrollTo(tester, checkbox());
      return store;
    }

    testWidgets('a checkbox, never a switch, off by default (AC6)', (
      tester,
    ) async {
      await startWithConsent(tester);
      expect(checkbox(), findsOneWidget);
      expect(
        tester.widget<DsCheckbox>(checkbox()).selection,
        DsCheckboxSelection.unchecked,
      );
      expect(find.text(_en.notificationSettingsMarketingLabel), findsOneWidget);
      // The switches are the optional service types only.
      expect(
        find.byType(DsSwitch),
        findsNWidgets(
          sl<FakeNotificationSettingsRemoteDataSource>().settings
              .where((s) => s.canDisable)
              .length,
        ),
      );
    });

    testWidgets('shows the weekly limit of R3', (tester) async {
      await startWithConsent(tester);
      expect(
        find.text(_en.notificationSettingsMarketingDescription(2)),
        findsOneWidget,
      );
    });

    testWidgets('in Russian and Kazakh too', (tester) async {
      for (final language in const ['ru', 'kk']) {
        final l10n = await _l10n(language);
        await startWithConsent(tester, locale: Locale(language));
        expect(
          find.text(l10n.notificationSettingsMarketingLabel),
          findsOneWidget,
        );
        expect(checkbox(), findsOneWidget);
      }
    });

    testWidgets('ticking records the consent; unticking withdraws it (AC7)', (
      tester,
    ) async {
      final store = await startWithConsent(tester);
      await tester.tap(checkbox());
      await settleClient(tester);
      expect(store.recorded, [true]);
      expect(
        tester.widget<DsCheckbox>(checkbox()).selection,
        DsCheckboxSelection.checked,
      );
      await tester.tap(checkbox());
      await settleClient(tester);
      expect(store.recorded, [true, false]);
      expect(
        tester.widget<DsCheckbox>(checkbox()).selection,
        DsCheckboxSelection.unchecked,
      );
    });

    testWidgets('a failed save keeps the box and says so', (tester) async {
      final store = await startWithConsent(tester);
      FakeCallControl.instance.failNext(FakeMarketingConsentStore.recordOp);
      await tester.tap(checkbox());
      await settleClient(tester);
      expect(store.recorded, isEmpty);
      expect(
        tester.widget<DsCheckbox>(checkbox()).selection,
        DsCheckboxSelection.unchecked,
      );
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('while saving the box is off and a second tap sends nothing', (
      tester,
    ) async {
      final store = await startWithConsent(tester);
      FakeCallControl.instance.hold(FakeMarketingConsentStore.recordOp);
      await tester.tap(checkbox());
      await tester.pump();
      await tester.tap(checkbox(), warnIfMissed: false);
      await tester.pump();
      expect(
        FakeCallControl.instance.calls(FakeMarketingConsentStore.recordOp),
        1,
      );
      expect(findLoadingActions(), findsNothing);
      FakeCallControl.instance.release(FakeMarketingConsentStore.recordOp);
      await settleClient(tester);
      expect(store.recorded, [true]);
    });

    testWidgets(
      'a new consent text: the box is off and a banner says why (A8)',
      (
        tester,
      ) async {
        await startWithConsent(tester, reset: true);
        expect(
          find.text(_en.notificationSettingsMarketingResetTitle),
          findsOneWidget,
        );
        expect(
          find.text(_en.notificationSettingsMarketingResetMessage),
          findsOneWidget,
        );
        expect(
          tester.widget<DsCheckbox>(checkbox()).selection,
          DsCheckboxSelection.unchecked,
        );
      },
    );

    testWidgets('no reset banner on an ordinary screen', (tester) async {
      await startWithConsent(tester);
      expect(
        find.text(_en.notificationSettingsMarketingResetTitle),
        findsNothing,
      );
    });

    testWidgets('a consent that is on shows ticked', (tester) async {
      await startWithConsent(tester, granted: true);
      expect(
        tester.widget<DsCheckbox>(checkbox()).selection,
        DsCheckboxSelection.checked,
      );
    });

    testWidgets(
      'a consent that cannot be read leaves the screen without the box',
      (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: _member);
        addTearDown(env.dispose);
        await pumpClientRoutes(
          tester,
          routes: clientNotificationsRoutes,
          path: ClientNotificationsPaths.settings,
        );
        expect(find.byType(DsListView), findsOneWidget);
        expect(checkbox(), findsNothing);
      },
    );
  });

  group('layout', () {
    testClientLayouts('the full list with consent and its banner', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeNotificationSettingsRemoteDataSource>().seed(_allTypes());
      await installFakeMarketingConsent(sl, resetForNewText: true);
      await layout.pump(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
      );
      await _scrollTo(tester, find.byType(DsCheckbox));
      expect(find.byType(DsCheckbox), findsOneWidget);
    });

    testClientLayouts('notification settings', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await layout.pump(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
      );
      expect(find.byType(DsListView), findsOneWidget);
    });
  });
}
