import 'package:auto_route/auto_route.dart';
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_deletion_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_restricted_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/deletion_notice_screen.dart';
import 'package:core/core_navigation/core_navigation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

PopScope<Object?> _popScope(WidgetTester tester) =>
    tester.widget<PopScope<Object?>>(
      find.byWidgetPredicate(
        (widget) => widget is PopScope<Object?> && widget.child is Scaffold,
      ),
    );

class _MockStackRouter extends Mock implements StackRouter {}

void main() {
  late CoreNavigationBloc navigation;
  late _MockStackRouter router;

  setUp(() {
    navigation = CoreNavigationBloc();
    router = _MockStackRouter();
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
  });

  tearDown(() => navigation.close());

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      StackRouterScope(
        controller: router,
        stateHash: 0,
        child: BlocProvider.value(
          value: navigation,
          child: MaterialApp(
            locale: locale,
            theme: DsTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientProfileLocalizations.delegate,
            ],
            supportedLocales: ClientProfileLocalizations.supportedLocales,
            home: screen,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('AccountRestrictedScreen', () {
    testWidgets('a suspension shows the reason, the end date, Appeal and '
        'Sign out (matrix: Suspended)', (tester) async {
      await pump(
        tester,
        AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.suspended,
            reason: 'Repeated no-shows',
            blockedUntil: DateTime(2099, 12, 12, 12),
            appealCaseId: 'case-1',
          ),
        ),
      );

      expect(find.text('Your account is suspended'), findsOneWidget);
      expect(find.text('Repeated no-shows'), findsOneWidget);
      expect(find.text('Suspended until December 12, 2099'), findsOneWidget);
      expect(find.text('Appeal'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('a ban has no end date (matrix: Banned)', (tester) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.banned,
            reason: 'Fraud',
            appealCaseId: 'case-2',
          ),
        ),
      );

      expect(find.text('Your account is banned'), findsOneWidget);
      expect(find.text('Fraud'), findsOneWidget);
      expect(find.textContaining('until'), findsNothing);
      expect(find.text('Appeal'), findsOneWidget);
    });

    testWidgets('without details: the generic reason, Sign out only '
        '(matrix: restricted at start)', (tester) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(status: UserStatus.suspended),
        ),
      );

      expect(find.text('A moderator restricted your account.'), findsOneWidget);
      expect(find.textContaining('until'), findsNothing);
      expect(find.text('Appeal'), findsNothing);
      expect(find.text('Sign out'), findsOneWidget);
      expect(find.byType(DsButton), findsNWidgets(2));
    });

    testWidgets('Appeal opens the appeal path with the decision id', (
      tester,
    ) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.banned,
            appealCaseId: 'case-2',
          ),
        ),
      );

      await tester.tap(find.text('Appeal'));
      await tester.pump();

      verify(
        () => router.pushPath<Object?>(
          ClientSafetyPaths.appealOf(
            'case-2',
            subject: AppealSubject.moderationDecision.name,
          ),
        ),
      ).called(1);
    });

    testWidgets('Sign out dispatches the logout', (tester) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.suspended,
            appealCaseId: 'case-1',
          ),
        ),
      );

      await tester.tap(find.text('Sign out'));
      await tester.pump();

      expect(navigation.state.nextCommand, isA<LoggedOutNavigationCommand>());
    });
  });

  group('AccountRestrictedScreen (review)', () {
    testWidgets('Check again refreshes the user', (tester) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(status: UserStatus.suspended),
        ),
      );

      await tester.tap(find.text('Check again'));
      await tester.pump();

      expect(navigation.state.nextCommand, isA<RefreshUserNavigationCommand>());
    });

    testWidgets('a past end date shows no date and the generic reason', (
      tester,
    ) async {
      await pump(
        tester,
        AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.suspended,
            reason: 'Old reason',
            blockedUntil: DateTime(2020),
          ),
        ),
      );

      expect(find.textContaining('until'), findsNothing);
      expect(find.text('Old reason'), findsNothing);
      expect(find.text('A moderator restricted your account.'), findsOneWidget);
      expect(find.text('Check again'), findsOneWidget);
    });

    testWidgets('a UTC timestamp is shown in the local zone, a date-only '
        'value as it is', (tester) async {
      final until = DateTime.utc(2099, 12, 12, 23, 30);
      await pump(
        tester,
        AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.suspended,
            blockedUntil: until,
          ),
        ),
      );
      final local = until.toLocal();
      expect(
        find.text('Suspended until December ${local.day}, ${local.year}'),
        findsOneWidget,
      );

      await pump(tester, AccountDeletionScreen(dueOn: DateTime(2026, 12, 31)));
      expect(
        find.text('It will be deleted on December 31, 2026.'),
        findsOneWidget,
      );
    });

    testWidgets('renders the dates in ru and kk', (tester) async {
      final screen = AccountRestrictedScreen(
        restriction: AccountRestriction(
          status: UserStatus.suspended,
          blockedUntil: DateTime(2099, 12, 12, 12),
        ),
      );
      await pump(tester, screen, locale: const Locale('ru'));
      expect(find.textContaining('12 декабря 2099'), findsOneWidget);
      expect(find.text('Проверить снова'), findsOneWidget);

      await pump(tester, screen, locale: const Locale('kk'));
      expect(find.textContaining('2099'), findsOneWidget);
      expect(find.text('Қайта тексеру'), findsOneWidget);

      await pump(
        tester,
        AccountDeletionScreen(dueOn: DateTime(2026, 12, 27)),
        locale: const Locale('ru'),
      );
      expect(find.textContaining('27 декабря 2026'), findsOneWidget);

      await pump(
        tester,
        AccountDeletionScreen(dueOn: DateTime(2026, 12, 27)),
        locale: const Locale('kk'),
      );
      expect(find.textContaining('2026'), findsOneWidget);
    });

    testWidgets('canPop: restricted never, deletion only for a guest', (
      tester,
    ) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(status: UserStatus.banned),
        ),
      );
      expect(
        _popScope(tester).canPop,
        isFalse,
      );

      await pump(tester, const AccountDeletionScreen());
      expect(
        _popScope(tester).canPop,
        isFalse,
      );

      await pump(tester, const AccountDeletionScreen(signedIn: false));
      expect(
        _popScope(tester).canPop,
        isTrue,
      );
    });
  });

  group('DeletionNoticeScreen', () {
    testWidgets('shows the date of the dueOn value and "Back to the app"', (
      tester,
    ) async {
      await pump(tester, const DeletionNoticeScreen(dueOn: '2026-12-27'));

      expect(find.text('Account deletion is pending'), findsOneWidget);
      expect(
        find.text('It will be deleted on December 27, 2026.'),
        findsOneWidget,
      );
      expect(find.text('Back to the app'), findsOneWidget);
      expect(find.text('Sign out'), findsNothing);
    });

    for (final dueOn in [null, '', 'someday']) {
      testWidgets('an unreadable or missing dueOn (${dueOn ?? 'null'}) shows '
          'no date', (tester) async {
        await pump(tester, DeletionNoticeScreen(dueOn: dueOn));

        expect(find.text('Account deletion is pending'), findsOneWidget);
        expect(find.textContaining('will be deleted'), findsNothing);
        expect(find.text('Back to the app'), findsOneWidget);
      });
    }
  });

  group('AccountDeletionScreen', () {
    testWidgets('a pending deletion shows the date and Sign out', (
      tester,
    ) async {
      await pump(
        tester,
        AccountDeletionScreen(dueOn: DateTime(2026, 12, 27)),
      );

      expect(find.text('Account deletion is pending'), findsOneWidget);
      expect(
        find.text('It will be deleted on December 27, 2026.'),
        findsOneWidget,
      );
      expect(find.text('Sign out'), findsOneWidget);

      await tester.tap(find.text('Sign out'));
      await tester.pump();

      expect(navigation.state.nextCommand, isA<LoggedOutNavigationCommand>());
    });

    testWidgets('a pending deletion without a date shows no date', (
      tester,
    ) async {
      await pump(tester, const AccountDeletionScreen());

      expect(find.text('Account deletion is pending'), findsOneWidget);
      expect(find.textContaining('will be deleted'), findsNothing);
    });

    testWidgets('a deleted account shows no date (matrix: Deleted status)', (
      tester,
    ) async {
      await pump(
        tester,
        AccountDeletionScreen(isDeleted: true, dueOn: DateTime(2026, 12, 27)),
      );

      expect(find.text('Your account has been deleted'), findsOneWidget);
      expect(find.textContaining('2026'), findsNothing);
    });

    testWidgets('a refused sign-in offers Back to the app and no sign out', (
      tester,
    ) async {
      await pump(
        tester,
        AccountDeletionScreen(dueOn: DateTime(2026, 12, 27), signedIn: false),
      );

      expect(find.text('Back to the app'), findsOneWidget);
      expect(find.text('Sign out'), findsNothing);
      expect(
        find.text('It will be deleted on December 27, 2026.'),
        findsOneWidget,
      );
    });
  });
}
