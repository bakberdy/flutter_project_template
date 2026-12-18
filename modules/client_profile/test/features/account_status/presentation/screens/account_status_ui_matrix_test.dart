// UI matrix of the full-screen account states on the real screens,
// `UserBloc`, use cases and repository; only the remote data source is a fake.
// The host route plays what the app's root resolver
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
final _suspendedDetailed = ClientViewer.suspended(
  reason: 'Repeated spam in event chats',
  blockedUntil: _until,
);
const _suspendedBare = ClientViewer.suspended();
const _bannedDetailed = ClientViewer.banned(reason: 'Fraud');
const _bannedBare = ClientViewer.banned();
final _deletionPending = ClientViewer.deletionPending(
  dueOn: DateTime(2027, 1, 12),
);
const _deleted = ClientViewer.deleted();

final _suspended = {_suspendedDetailed, _suspendedBare};
final _banned = {_bannedDetailed, _bannedBare};
final _restricted = {..._suspended, ..._banned};
final _allViewers = [
  _guest,
  _active,
  _unverifiedPhone,
  _suspendedDetailed,
  _suspendedBare,
  _bannedDetailed,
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
        ).wrappedRoute(context),
        UserStatus.deletionRequested => const AccountDeletionScreen(),
        UserStatus.deleted => const AccountDeletionScreen(isDeleted: true),
        UserStatus.active => const SizedBox.shrink(key: Key('main-shell')),
      };
    },
  );
}

/// The restricted page with the cubit its route provides.
class _Restricted extends StatelessWidget {
  const _Restricted({required this.restriction});

  final AccountRestriction restriction;

  @override
  Widget build(BuildContext context) =>
      AccountRestrictedScreen(restriction: restriction).wrappedRoute(context);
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
    brq: 'Account states',
    when: _suspended,
    finder: () => find.text(_en.accountRestrictedSuspendedTitle),
  ),
  ShownWhen(
    'the banned title',
    brq: 'Account states',
    when: _banned,
    finder: () => find.text(_en.accountRestrictedBannedTitle),
  ),
  ShownWhen(
    'the neutral message, whatever the reason was',
    brq: 'Account states',
    when: _restricted,
    finder: () => find.text(_en.accountRestrictedMessage),
  ),
  ShownWhen(
    'the end date of a suspension',
    brq: 'Account states',
    when: {_suspendedDetailed},
    finder: () => find.text(_en.accountRestrictedUntil(_until)),
  ),
  ShownWhen(
    'Sign out',
    brq: 'Account states (a restricted session offers Sign out)',
    when: {..._restricted, _deletionPending, _deleted},
    finder: () => _button(_en.accountRestrictedSignOut),
  ),
  ShownWhen(
    'Check again',
    brq: 'Account states',
    when: _restricted,
    finder: () => _button(_en.accountRestrictedCheckAgain),
  ),
  ShownWhen(
    'the deletion-pending title',
    brq: 'Account states',
    when: {_deletionPending},
    finder: () => find.text(_en.userDeletionRequestedTitle),
  ),
  ShownWhen(
    'the deleted title',
    brq: 'Account states',
    when: {_deleted},
    finder: () => find.text(_en.userDeletedTitle),
  ),
  ShownWhen(
    'no full-screen state at all',
    brq: 'Account states',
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
      await _pump(tester, _suspendedDetailed);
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

    testWidgets('Sign out is the main action', (tester) async {
      await _pump(tester, _bannedBare);
      final primary = tester.widgetList<DsButton>(find.byType(DsButton)).first;
      expect(primary.label, _en.accountRestrictedSignOut);
    });

    testWidgets('Check again asks the app for the account state', (
      tester,
    ) async {
      final shell = await _pump(tester, _suspendedDetailed);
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
              builder: (_) => _Restricted(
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
              builder: (_) => _Restricted(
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
      expect(find.text(_en.accountRestrictedMessage), findsOneWidget);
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
        _suspendedDetailed,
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
      _suspendedDetailed,
      _bannedDetailed,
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
              builder: (_) => _Restricted(
                restriction: AccountRestriction(
                  status: UserStatus.suspended,
                  reason:
                      'Многократная рассылка рекламы в чатах событий и обман '
                      'участников; Чаттарда қайталанған жарнама тарату және '
                      'қатысушыларды алдау',
                  blockedUntil: _until,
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
