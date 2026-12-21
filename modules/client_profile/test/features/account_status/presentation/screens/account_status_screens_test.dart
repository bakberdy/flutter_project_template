import 'package:auto_route/auto_route.dart';
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/common/domain/repositories/support_contact_repository.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_deletion_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_restricted_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/deletion_notice_screen.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/get_support_contact_use_case.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/open_support_contact_use_case.dart';
import 'package:client_profile/src/features/support_contact/presentation/blocs/support_contact/support_contact_bloc.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' hide id;
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/accessibility_guidelines.dart';

PopScope<Object?> _popScope(WidgetTester tester) =>
    tester.widget<PopScope<Object?>>(
      find.byWidgetPredicate(
        (widget) => widget is PopScope<Object?> && widget.child is Scaffold,
      ),
    );

class _MockStackRouter extends Mock implements StackRouter {}

class _MockSource extends Mock implements SupportContactRepository {}

/// The restricted page.
class _Restricted extends StatelessWidget {
  const _Restricted({required this.restriction});

  final AccountRestriction restriction;

  @override
  Widget build(BuildContext context) =>
      AccountRestrictedScreen(restriction: restriction);
}

void main() {
  late RecordingNavigationController navigation;
  late _MockStackRouter router;
  late _MockSource source;
  late FakeExternalLinkRepository launcher;

  setUp(() {
    source = _MockSource();
    when(source.read).thenAnswer((_) async => const Right(null));
    launcher = FakeExternalLinkRepository();
    sl.registerFactory(
      () => SupportContactBloc(
        GetSupportContactUseCase(source),
        OpenSupportContactUseCase(source, launcher),
      ),
    );
    navigation = RecordingNavigationController();
    router = _MockStackRouter();
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
  });

  tearDown(() async {
    await sl.reset();
    await navigation.dispose();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      StackRouterScope(
        controller: router,
        stateHash: 0,
        child: RepositoryProvider<NavigationController>.value(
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
    Widget restricted(AccountRestriction restriction) =>
        _Restricted(restriction: restriction);

    testWidgets('a suspension shows a neutral message and the end date', (
      tester,
    ) async {
      await pump(
        tester,
        restricted(
          AccountRestriction(
            status: UserStatus.suspended,
            reason: 'Internal note',
            blockedUntil: DateTime(2099, 12, 12, 12),
          ),
        ),
      );

      expect(find.text('Your account is suspended'), findsOneWidget);
      expect(
        find.text('Access to this account is limited for now.'),
        findsOneWidget,
      );
      expect(find.text('Internal note'), findsNothing);
      expect(find.text('Suspended until December 12, 2099'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('a ban has no end date', (tester) async {
      await pump(
        tester,
        restricted(const AccountRestriction(status: UserStatus.banned)),
      );

      expect(find.text('Your account is blocked'), findsOneWidget);
      expect(find.textContaining('until'), findsNothing);
    });

    testWidgets('without a support contact there is no contact entry', (
      tester,
    ) async {
      await pump(
        tester,
        restricted(const AccountRestriction(status: UserStatus.suspended)),
      );

      expect(find.text('Contact support'), findsNothing);
      expect(find.byType(DsButton), findsNWidgets(2));
    });

    testWidgets('with a support contact the entry opens it', (tester) async {
      when(
        source.read,
      ).thenAnswer((_) async => const Right('help@example.com'));
      await pump(
        tester,
        restricted(const AccountRestriction(status: UserStatus.suspended)),
      );

      await tester.tap(find.text('Contact support'));
      await tester.pump();

      expect(launcher.opened, [Uri.parse('mailto:help@example.com')]);
    });

    testWidgets('a contact that cannot be opened says so', (tester) async {
      when(
        source.read,
      ).thenAnswer((_) async => const Right('help@example.com'));
      launcher.canOpen = false;
      await pump(
        tester,
        restricted(const AccountRestriction(status: UserStatus.suspended)),
      );

      await tester.tap(find.text('Contact support'));
      await tester.pump();

      expect(
        find.text('Could not open the contact. Try again later.'),
        findsOneWidget,
      );
    });

    testWidgets('Sign out dispatches the logout', (tester) async {
      await pump(
        tester,
        restricted(const AccountRestriction(status: UserStatus.suspended)),
      );

      await tester.tap(find.text('Sign out'));
      await tester.pump();

      expect(navigation.sent.firstOrNull, isA<LoggedOutCommand>());
    });

    testWidgets('Check again refreshes the user', (tester) async {
      await pump(
        tester,
        restricted(const AccountRestriction(status: UserStatus.suspended)),
      );

      await tester.tap(find.text('Check again'));
      await tester.pump();

      expect(navigation.sent.firstOrNull, isA<RefreshUserCommand>());
    });

    testWidgets('a past end date shows no date', (tester) async {
      await pump(
        tester,
        restricted(
          AccountRestriction(
            status: UserStatus.suspended,
            blockedUntil: DateTime(2020),
          ),
        ),
      );

      expect(find.textContaining('until'), findsNothing);
      expect(find.text('Check again'), findsOneWidget);
    });

    testWidgets('a UTC timestamp is shown in the local zone, a date-only '
        'value as it is', (tester) async {
      final until = DateTime.utc(2099, 12, 12, 23, 30);
      await pump(
        tester,
        restricted(
          AccountRestriction(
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
      final screen = restricted(
        AccountRestriction(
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
        restricted(const AccountRestriction(status: UserStatus.banned)),
      );
      expect(_popScope(tester).canPop, isFalse);

      await pump(tester, const AccountDeletionScreen());
      expect(_popScope(tester).canPop, isFalse);

      await pump(tester, const AccountDeletionScreen(signedIn: false));
      expect(_popScope(tester).canPop, isTrue);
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

      expect(navigation.sent.firstOrNull, isA<LoggedOutCommand>());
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

  group('accessibility', () {
    final screens = <String, Widget Function()>{
      'AccountRestrictedScreen': () => _Restricted(
        restriction: AccountRestriction(
          status: UserStatus.suspended,
          blockedUntil: DateTime(2099, 12, 12, 12),
        ),
      ),
      'DeletionNoticeScreen': () =>
          const DeletionNoticeScreen(dueOn: '2026-12-27'),
      'AccountDeletionScreen': () =>
          AccountDeletionScreen(dueOn: DateTime(2026, 12, 27)),
    };

    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets('$name meets the tap-target, label and contrast guidelines', (
        tester,
      ) async {
        when(
          source.read,
        ).thenAnswer((_) async => const Right('help@example.com'));
        await pump(tester, screen());
        await tester.pump();

        await expectAccessibilityGuidelines(tester);
      });

      testWidgets('$name reflows without clipping at 200 % text on a phone', (
        tester,
      ) async {
        when(
          source.read,
        ).thenAnswer((_) async => const Right('help@example.com'));
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pump(tester, screen());
        await tester.pump();

        expect(tester.takeException(), isNull);
      });
    }
  });
}
