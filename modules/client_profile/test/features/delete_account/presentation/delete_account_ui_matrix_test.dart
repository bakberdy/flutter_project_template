// UI matrix of "Delete account" (BRQ-02 S5, R7, AC8, A7; spec-102-7), on the
// real screen, bloc, use cases and repository; only the remote data source is
// a fake.
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);
const _suspended = ClientViewer.suspended(reason: 'Spam');
const _banned = ClientViewer.banned(reason: 'Fraud');
final _deletionPending = ClientViewer.deletionPending(
  dueOn: DateTime(2027, 1, 12),
);
const _deleted = ClientViewer.deleted();

/// A restricted session keeps "delete my account" (`x-allow-restricted-session`
/// of the contract); a pending or finished deletion has no session left.
final _withSession = {_member, _unverifiedPhone, _suspended, _banned};
final _allViewers = [
  _guest,
  _member,
  _unverifiedPhone,
  _suspended,
  _banned,
  _deletionPending,
  _deleted,
];

Finder _deleteButton() => find.byWidgetPredicate(
  (widget) => widget is DsButton && widget.tone == DsActionTone.destructive,
);

Finder _consequences() => find.byType(DsListGroup);

final _matrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the consequences before anything is sent',
    brq: 'BRQ-02 S5 step 1, spec-102-7 (consequences first)',
    when: _withSession,
    finder: _consequences,
  ),
  ShownWhen(
    'the Delete account button',
    brq: 'BRQ-02 S5 step 1',
    when: _withSession,
    finder: _deleteButton,
  ),
  ShownWhen(
    'the load-failed state with Retry',
    brq: 'spec-102-7 (offline / error: answer state with Retry; no session)',
    when: {_guest, _deletionPending, _deleted},
    finder: () => find.byType(DsAnswerPage),
  ),
];

Future<ClientTestRouter> _pump(
  WidgetTester tester,
  ClientViewer viewer, {
  Locale locale = const Locale('en'),
  String? reason,
  void Function(FakeAccountDeletionRemoteDataSource fake)? seed,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  seed?.call(sl<FakeAccountDeletionRemoteDataSource>());
  return pumpClientRoutes(
    tester,
    routes: clientProfilePublicRoutes,
    path: ClientProfilePaths.deleteAccountFor(reason: reason),
    locale: locale,
  );
}

Future<void> _openConfirmation(WidgetTester tester) async {
  await tester.tap(_deleteButton());
  await settleClient(tester);
}

/// The confirmation sheet on top of the screen.
Finder _sheet() => find.byWidgetPredicate((widget) => widget is DsBottomSheet);

Finder _confirmButton(ClientProfileLocalizations l10n) => find.descendant(
  of: _sheet(),
  matching: find.widgetWithText(DsButton, l10n.deleteAccountConfirm),
);

// The environment replaces the instance on every `create`.
FakeCallControl get calls => FakeCallControl.instance;

void main() {
  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in _allViewers) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await _pump(tester, viewer, locale: locale);
          expectShownWhen(_matrix, viewer);
        });
      }
    }

    testWidgets('a guest sees no consequences and nothing is sent', (
      tester,
    ) async {
      await _pump(tester, _guest);
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(find.text(l10n.deleteAccountHeadline), findsNothing);
      expect(calls.calls(FakeAccountDeletionRemoteDataSource.requestOp), 0);
    });
  });

  group('the consequences', () {
    testWidgets('are counted from the preview, in en and ru', (tester) async {
      for (final locale in const [Locale('en'), Locale('ru')]) {
        await _pump(tester, _member, locale: locale);
        final l10n = await loadProfileL10n(locale);
        expect(find.text(l10n.deleteAccountHeadline), findsOneWidget);
        expect(find.text(l10n.deleteAccountEvents(2, 5)), findsOneWidget);
        expect(find.text(l10n.deleteAccountJoins(3, 1)), findsOneWidget);
        expect(find.text(l10n.deleteAccountErasure(15)), findsOneWidget);
        expect(find.text(l10n.deleteAccountDeletedUser), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('no events or joins: the lines say there is nothing', (
      tester,
    ) async {
      await _pump(
        tester,
        _member,
        seed: (fake) => fake
          ..futureOrganizedEvents = 0
          ..notifiedParticipants = 0
          ..activeJoins = 0
          ..waitlistEntries = 0,
      );
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(find.text(l10n.deleteAccountEvents(0, 0)), findsOneWidget);
      expect(find.text(l10n.deleteAccountJoins(0, 0)), findsOneWidget);
      expect(find.text(l10n.deleteAccountEvents(2, 5)), findsNothing);
    });

    testWidgets('opening the screen sends no deletion', (tester) async {
      await _pump(tester, _member);
      expect(calls.calls(FakeAccountDeletionRemoteDataSource.previewOp), 1);
      expect(calls.calls(FakeAccountDeletionRemoteDataSource.requestOp), 0);
    });
  });

  group('the confirmation (irreversible)', () {
    testWidgets('Delete opens it and sends nothing yet', (tester) async {
      await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      await _openConfirmation(tester);
      expect(_sheet(), findsOneWidget);
      expect(
        find.descendant(
          of: _sheet(),
          matching: find.text(l10n.deleteAccountDialogTitle),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.deleteAccountDialogMessage), findsOneWidget);
      expect(calls.calls(FakeAccountDeletionRemoteDataSource.requestOp), 0);
    });

    testWidgets('Dismiss changes nothing: no request, nothing handed over', (
      tester,
    ) async {
      final shell = await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      await _openConfirmation(tester);
      await tester.tap(find.widgetWithText(DsButton, l10n.dismiss));
      await settleClient(tester);
      expect(_sheet(), findsNothing);
      expect(calls.calls(FakeAccountDeletionRemoteDataSource.requestOp), 0);
      expect(shell.deletionsRequested, isEmpty);
      expect(_deleteButton(), findsOneWidget);
    });

    testWidgets('Confirm sends the request and hands the date to the shell', (
      tester,
    ) async {
      final shell = await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      await _openConfirmation(tester);
      await tester.tap(_confirmButton(l10n));
      await settleClient(tester);
      final fake = sl<FakeAccountDeletionRemoteDataSource>();
      expect(calls.calls(FakeAccountDeletionRemoteDataSource.requestOp), 1);
      expect(fake.requestedReasons, [DeletionReason.userRequest]);
      // The server sends a date; the shell is told that day.
      final handed = shell.deletionsRequested.single;
      expect(
        (handed.year, handed.month, handed.day),
        (
          fake.deletionDueOn.year,
          fake.deletionDueOn.month,
          fake.deletionDueOn.day,
        ),
      );
      expect(_sheet(), findsNothing);
    });

    testWidgets('the reason of a consent withdrawal travels with it (A7)', (
      tester,
    ) async {
      await _pump(
        tester,
        _member,
        reason: DeleteAccountReason.consentWithdrawn.name,
      );
      final l10n = await loadProfileL10n(const Locale('en'));
      await _openConfirmation(tester);
      await tester.tap(_confirmButton(l10n));
      await settleClient(tester);
      expect(sl<FakeAccountDeletionRemoteDataSource>().requestedReasons, [
        DeletionReason.consentWithdrawn,
      ]);
    });

    testWidgets('an unknown reason is a request of the user', (tester) async {
      await _pump(tester, _member, reason: 'something-else');
      final l10n = await loadProfileL10n(const Locale('en'));
      await _openConfirmation(tester);
      await tester.tap(_confirmButton(l10n));
      await settleClient(tester);
      expect(sl<FakeAccountDeletionRemoteDataSource>().requestedReasons, [
        DeletionReason.userRequest,
      ]);
    });

    testWidgets('a failed request: reason in a Snackbar, screen stays, can be '
        'repeated', (tester) async {
      final shell = await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      calls.failNext(
        FakeAccountDeletionRemoteDataSource.requestOp,
      );
      await _openConfirmation(tester);
      await tester.tap(_confirmButton(l10n));
      await settleClient(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(shell.deletionsRequested, isEmpty);
      expect(_deleteButton(), findsOneWidget);
      // Repeat.
      await _openConfirmation(tester);
      await tester.tap(_confirmButton(l10n));
      await settleClient(tester);
      expect(calls.calls(FakeAccountDeletionRemoteDataSource.requestOp), 2);
      expect(shell.deletionsRequested, hasLength(1));
    });
  });

  group('load states', () {
    testWidgets('offline: the state with Retry and no consequences', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      calls.failNextOffline(FakeAccountDeletionRemoteDataSource.previewOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.deleteAccountFor(),
      );
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(find.text(l10n.sessionsOfflineTitle), findsOneWidget);
      expect(find.text(l10n.sessionsRetry), findsOneWidget);
      expect(_consequences(), findsNothing);
      expect(_deleteButton(), findsNothing);
    });

    testWidgets('a server error: the error state with Retry', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      calls.failNext(FakeAccountDeletionRemoteDataSource.previewOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.deleteAccountFor(),
      );
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(find.text(l10n.deleteAccountErrorTitle), findsOneWidget);
      expect(_deleteButton(), findsNothing);
    });

    testWidgets('first load shows the loading state, then the consequences', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      calls.hold(FakeAccountDeletionRemoteDataSource.previewOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.deleteAccountFor(),
      );
      expect(find.byType(DsAnswerPage), findsOneWidget);
      expect(_deleteButton(), findsNothing);
      calls.release(FakeAccountDeletionRemoteDataSource.previewOp);
      await settleClient(tester);
      expect(_deleteButton(), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('delete account', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeAccountDeletionRemoteDataSource>()
        ..futureOrganizedEvents = 12
        ..notifiedParticipants = 148
        ..activeJoins = 31
        ..waitlistEntries = 9;
      await layout.pump(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.deleteAccountFor(),
      );
      expect(_deleteButton(), findsOneWidget);
    });
  });
}
