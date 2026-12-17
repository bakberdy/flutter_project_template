// UI matrix of the full-screen account states (BRQ-01 A19, FR-010; spec-101-6)
// on the real screens, `UserBloc`, use cases and repository; only the remote
// data source is a fake. The host route plays what the app's root resolver
// does (`clientRoutesForUserState` of `apps/client_app`, tested there): a
// suspended or banned user gets the restricted state, a pending or deleted
// account the deletion state, anyone else neither.

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_deletion_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_restricted_screen.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

final _until = DateTime.now().add(const Duration(days: 9));

const _guest = ClientViewer.guest;
const _active = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);
final _suspendedWithAppeal = ClientViewer.suspended(
  reason: 'Repeated spam in event chats',
  blockedUntil: _until,
  appealCaseId: 'case-9',
);
const _suspendedBare = ClientViewer.suspended();
const _bannedWithAppeal = ClientViewer.banned(
  reason: 'Fraud',
  appealCaseId: 'case-7',
);
const _bannedBare = ClientViewer.banned();
final _deletionPending = ClientViewer.deletionPending(
  dueOn: DateTime(2027, 1, 12),
);
const _deleted = ClientViewer.deleted();

final _suspended = {_suspendedWithAppeal, _suspendedBare};
final _banned = {_bannedWithAppeal, _bannedBare};
final _restricted = {..._suspended, ..._banned};
final _allViewers = [
  _guest,
  _active,
  _unverifiedPhone,
  _suspendedWithAppeal,
  _suspendedBare,
  _bannedWithAppeal,
  _bannedBare,
  _deletionPending,
  _deleted,
];

late ClientProfileLocalizations _en;

/// The start of the "Suspended until {date}" line, whatever the date.
String _untilPrefix() =>
    _en.accountRestrictedUntil(DateTime(2000)).split(' ').take(2).join(' ');

/// The words no UI text may use (CLAUDE.md, main rule 4).
const _forbidden = ['проверено', 'безопасно', 'checked'];

/// The page the resolver of the app opens for the user the real `UserBloc`
/// holds.
class _Host extends StatelessWidget {
  const _Host();

  @override
  Widget build(BuildContext context) => BlocBuilder<UserBloc, UserState>(
    builder: (context, state) {
      final user = state.user;
      if (user == null) return const SizedBox.shrink(key: Key('main-shell'));
      return switch (user.status) {
        UserStatus.suspended || UserStatus.banned => AccountRestrictedScreen(
          restriction:
              user.restriction ?? AccountRestriction(status: user.status),
        ),
        UserStatus.deletionRequested => const AccountDeletionScreen(),
        UserStatus.deleted => const AccountDeletionScreen(isDeleted: true),
        UserStatus.active => const SizedBox.shrink(key: Key('main-shell')),
      };
    },
  );
}

final _hostRoutes = <AutoRoute>[
  AutoRoute(
    page: PageInfo('AccountStatusHost', builder: (_) => const _Host()),
    path: '/host',
  ),
];

Future<ClientTestRouter> _pump(
  WidgetTester tester,
  ClientViewer viewer, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  return pumpClientRoutes(
    tester,
    routes: _hostRoutes,
    path: '/host',
    locale: locale,
    size: size,
    textScale: textScale,
  );
}

/// The screen takes the system Back away.
Finder _blocksBack() =>
    find.byWidgetPredicate((widget) => widget is PopScope && !widget.canPop);

Finder _button(String label) => find.widgetWithText(DsButton, label);

final _matrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the suspended title',
    brq: 'BRQ-01 A19 (suspended: full-screen state)',
    when: _suspended,
    finder: () => find.text(_en.accountRestrictedSuspendedTitle),
  ),
  ShownWhen(
    'the banned title',
    brq: 'BRQ-01 A19 (banned: full-screen state)',
    when: _banned,
    finder: () => find.text(_en.accountRestrictedBannedTitle),
  ),
  ShownWhen(
    'the reason the moderator gave',
    brq: 'BRQ-01 A19 (reason)',
    when: {_suspendedWithAppeal},
    finder: () => find.text('Repeated spam in event chats'),
  ),
  ShownWhen(
    'the generic reason when the reason is not known',
    brq: 'spec-101-6 D2 (restricted, no details: generic reason)',
    when: {_suspendedBare, _bannedBare},
    finder: () => find.text(_en.accountRestrictedGenericReason),
  ),
  ShownWhen(
    'the end date of a suspension',
    brq: 'BRQ-01 A19 (end date), spec-101-6 I/O "Suspended"',
    when: {_suspendedWithAppeal},
    finder: () => find.text(_en.accountRestrictedUntil(_until)),
  ),
  ShownWhen(
    'the Appeal action (only with an appeal case)',
    brq: 'BRQ-01 A19 (appeal link), spec-101-6 D5',
    when: {_suspendedWithAppeal, _bannedWithAppeal},
    finder: () => _button(_en.accountRestrictedAppeal),
  ),
  ShownWhen(
    'Sign out',
    brq:
        'spec-101-6 (a restricted session offers only Sign out and Appeal; a '
        'signed-in deletion state only Sign out)',
    when: {..._restricted, _deletionPending, _deleted},
    finder: () => _button(_en.accountRestrictedSignOut),
  ),
  ShownWhen(
    'Check again',
    brq: 'spec-101-6 review #4 (a way out when the restriction ends)',
    when: _restricted,
    finder: () => _button(_en.accountRestrictedCheckAgain),
  ),
  ShownWhen(
    'the deletion-pending title',
    brq: 'BRQ-01 A19 (pending deletion: full-screen state)',
    when: {_deletionPending},
    finder: () => find.text(_en.userDeletionRequestedTitle),
  ),
  ShownWhen(
    'the deleted title',
    brq: 'BRQ-01 account state Deleted',
    when: {_deleted},
    finder: () => find.text(_en.userDeletedTitle),
  ),
  ShownWhen(
    'no full-screen state at all',
    brq: 'BRQ-01 account states (an active user keeps the app)',
    when: {_guest, _active, _unverifiedPhone},
    finder: () => find.byKey(const Key('main-shell')),
  ),
];

void main() {
  setUpAll(() async => _en = await loadProfileL10n(const Locale('en')));

  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in _allViewers) {
        testWidgets('${viewer.label} ${viewer.hashCode} in '
            '${locale.languageCode}', (tester) async {
          await _pump(tester, viewer, locale: locale);
          // The labels of the matrix are English: in another locale check the
          // screens themselves.
          if (locale.languageCode == 'en') {
            expectShownWhen(_matrix, viewer);
          } else {
            final l10n = await loadProfileL10n(locale);
            final shown = _restricted.contains(viewer)
                ? find.text(
                    _banned.contains(viewer)
                        ? l10n.accountRestrictedBannedTitle
                        : l10n.accountRestrictedSuspendedTitle,
                  )
                : viewer == _deletionPending
                ? find.text(l10n.userDeletionRequestedTitle)
                : viewer == _deleted
                ? find.text(l10n.userDeletedTitle)
                : find.byKey(const Key('main-shell'));
            expect(shown, findsOneWidget);
          }
        });
      }
    }
  });

  group('the restricted state', () {
    testWidgets('has no Back, no app bar and no navigation bar', (
      tester,
    ) async {
      await _pump(tester, _suspendedWithAppeal);
      expect(find.byType(DsAppBar), findsNothing);
      expect(_blocksBack(), findsOneWidget);
    });

    testWidgets('Sign out signs the user out', (tester) async {
      final shell = await _pump(tester, _bannedBare);
      expect(shell.signOutRequested, isFalse);
      await tester.tap(_button(_en.accountRestrictedSignOut));
      await tester.pump();
      expect(shell.signOutRequested, isTrue);
    });

    testWidgets('Sign out is the main action when there is nothing to '
        'appeal', (tester) async {
      await _pump(tester, _bannedBare);
      final primary = tester.widgetList<DsButton>(find.byType(DsButton)).first;
      expect(primary.label, _en.accountRestrictedSignOut);
    });

    testWidgets('Appeal opens the appeal of the moderation decision', (
      tester,
    ) async {
      final shell = await _pump(tester, _suspendedWithAppeal);
      await tester.tap(_button(_en.accountRestrictedAppeal));
      await tester.pump();
      expect(shell.pushedPaths, [
        ClientSafetyPaths.appealOf(
          'case-9',
          subject: AppealSubject.moderationDecision.name,
        ),
      ]);
      expect(shell.signOutRequested, isFalse);
    });

    testWidgets('Check again asks the app for the account state', (
      tester,
    ) async {
      final shell = await _pump(tester, _suspendedWithAppeal);
      await tester.tap(_button(_en.accountRestrictedCheckAgain));
      await tester.pump();
      expect(shell.userRefreshRequested, isTrue);
      expect(shell.signOutRequested, isFalse);
    });

    testWidgets('a ban shows no end date even when one is known', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _bannedBare);
      addTearDown(env.dispose);
      await pumpClientRoutes(
        tester,
        routes: [
          AutoRoute(
            page: PageInfo(
              'BannedWithDate',
              builder: (_) => AccountRestrictedScreen(
                restriction: AccountRestriction(
                  status: UserStatus.banned,
                  reason: 'Fraud',
                  blockedUntil: _until,
                ),
              ),
            ),
            path: '/state',
          ),
        ],
        path: '/state',
      );
      expect(find.text(_en.accountRestrictedBannedTitle), findsOneWidget);
      expect(
        find.textContaining(_untilPrefix()),
        findsNothing,
      );
    });

    testWidgets('a suspension that already ended shows no date and no old '
        'reason', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _active);
      addTearDown(env.dispose);
      await pumpClientRoutes(
        tester,
        routes: [
          AutoRoute(
            page: PageInfo(
              'EndedSuspension',
              builder: (_) => AccountRestrictedScreen(
                restriction: AccountRestriction(
                  status: UserStatus.suspended,
                  reason: 'Old reason',
                  blockedUntil: DateTime.now().subtract(
                    const Duration(days: 1),
                  ),
                ),
              ),
            ),
            path: '/state',
          ),
        ],
        path: '/state',
      );
      expect(find.text('Old reason'), findsNothing);
      expect(find.text(_en.accountRestrictedGenericReason), findsOneWidget);
      expect(
        find.textContaining(_untilPrefix()),
        findsNothing,
      );
    });
  });

  group('the deletion state', () {
    Future<ClientTestRouter> pumpDeletion(
      WidgetTester tester, {
      DateTime? dueOn,
      bool isDeleted = false,
      bool signedIn = true,
      Locale locale = const Locale('en'),
    }) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      return pumpClientRoutes(
        tester,
        routes: [
          AutoRoute(
            page: PageInfo('Base', builder: (_) => const SizedBox.shrink()),
            path: '/base',
          ),
          AutoRoute(
            page: PageInfo(
              'Deletion',
              builder: (_) => AccountDeletionScreen(
                dueOn: dueOn,
                isDeleted: isDeleted,
                signedIn: signedIn,
              ),
            ),
            path: '/state',
          ),
        ],
        path: '/state',
        locale: locale,
      );
    }

    testWidgets('pending with its date: the date, Sign out only', (
      tester,
    ) async {
      final shell = await pumpDeletion(tester, dueOn: DateTime(2027, 1, 12));
      expect(find.text(_en.userDeletionRequestedTitle), findsOneWidget);
      expect(
        find.text(_en.userDeletionRequestedDueOn(DateTime(2027, 1, 12))),
        findsOneWidget,
      );
      expect(_button(_en.userDeletionBackToApp), findsNothing);
      await tester.tap(_button(_en.userDeletionSignOut));
      await tester.pump();
      expect(shell.signOutRequested, isTrue);
    });

    testWidgets('pending without a known date shows no date line', (
      tester,
    ) async {
      await pumpDeletion(tester);
      expect(find.text(_en.userDeletionRequestedTitle), findsOneWidget);
      expect(
        find.textContaining(
          _en
              .userDeletionRequestedDueOn(DateTime(2000))
              .split(' ')
              .take(5)
              .join(' '),
        ),
        findsNothing,
      );
    });

    testWidgets('deleted: no date, even when one is given', (tester) async {
      await pumpDeletion(
        tester,
        isDeleted: true,
        dueOn: DateTime(2027, 1, 12),
      );
      expect(find.text(_en.userDeletedTitle), findsOneWidget);
      expect(find.text(_en.userDeletedMessage), findsOneWidget);
      expect(find.text(_en.userDeletionRequestedTitle), findsNothing);
      expect(
        find.text(_en.userDeletionRequestedDueOn(DateTime(2027, 1, 12))),
        findsNothing,
      );
    });

    testWidgets('a sign-in refused for a pending deletion: Back to the app '
        'only, no Sign out', (tester) async {
      final shell = await pumpDeletion(
        tester,
        dueOn: DateTime(2027, 1, 12),
        signedIn: false,
      );
      expect(_button(_en.userDeletionSignOut), findsNothing);
      expect(_button(_en.userDeletionBackToApp), findsOneWidget);
      expect(
        find.text(_en.userDeletionRequestedDueOn(DateTime(2027, 1, 12))),
        findsOneWidget,
      );
      await tester.tap(_button(_en.userDeletionBackToApp));
      await tester.pump();
      expect(shell.signOutRequested, isFalse);
    });

    testWidgets('a signed-in deletion state cannot be left with Back', (
      tester,
    ) async {
      await pumpDeletion(tester);
      expect(_blocksBack(), findsOneWidget);
    });
  });

  group('texts', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      for (final viewer in [
        _suspendedWithAppeal,
        _bannedBare,
        _deletionPending,
        _deleted,
      ]) {
        testWidgets('${viewer.label} in ${locale.languageCode} uses none of '
            'the forbidden words', (tester) async {
          await _pump(tester, viewer, locale: locale);
          final texts = [
            for (final text in tester.widgetList<Text>(find.byType(Text)))
              (text.data ?? text.textSpan?.toPlainText() ?? '').toLowerCase(),
          ];
          for (final word in _forbidden) {
            expect(
              texts.where((text) => text.contains(word)),
              isEmpty,
              reason: '"$word" is not allowed in UI texts',
            );
          }
        });
      }
    }
  });

  group('layout', () {
    for (final viewer in [
      _suspendedWithAppeal,
      _bannedWithAppeal,
      _deletionPending,
    ]) {
      testClientLayouts('state of ${viewer.label}', (tester, layout) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        await layout.pump(tester, routes: _hostRoutes, path: '/host');
        expect(find.byType(DsAnswerPage), findsOneWidget);
      });
    }

    testClientLayouts('state with a very long reason', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _active);
      addTearDown(env.dispose);
      await layout.pump(
        tester,
        routes: [
          AutoRoute(
            page: PageInfo(
              'LongReason',
              builder: (_) => AccountRestrictedScreen(
                restriction: AccountRestriction(
                  status: UserStatus.suspended,
                  reason:
                      'Многократная рассылка рекламы в чатах событий и обман '
                      'участников; Чаттарда қайталанған жарнама тарату және '
                      'қатысушыларды алдау',
                  blockedUntil: _until,
                  appealCaseId: 'case-9',
                ),
              ),
            ),
            path: '/state',
          ),
        ],
        path: '/state',
      );
      expect(find.byType(DsAnswerPage), findsOneWidget);
    });
  });
}
