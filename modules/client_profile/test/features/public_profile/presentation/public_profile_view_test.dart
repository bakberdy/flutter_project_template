import 'dart:async';
import 'dart:convert';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile_image.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_reputation.dart';
import 'package:client_profile/src/features/public_profile/domain/failures/profile_not_available_failure.dart';
import 'package:client_profile/src/features/public_profile/domain/failures/user_deleted_failure.dart';
import 'package:client_profile/src/features/public_profile/domain/usecases/get_public_profile_use_case.dart';
import 'package:client_profile/src/features/public_profile/presentation/blocs/public_profile/public_profile_bloc.dart';
import 'package:client_profile/src/features/public_profile/presentation/widgets/public_profile_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/package_file.dart';
import '../support/public_profile_fixtures.dart';

class _MockUseCase extends Mock implements GetPublicProfileUseCase {}

class _MockCurrentUser extends Mock implements CurrentUserReader {}

/// Words the product never uses about a person (BRQ-02 R10).
final _forbidden = {
  'en': RegExp('verif|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|проверк|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

/// What only the owner may see (BRQ-02 R1, AC1).
final _private = RegExp(
  r'reliab|phone|birth|age\b|gender|location|надёжн|телефон|рожден|возраст|'
  'сенімді|туған',
  caseSensitive: false,
);

void main() {
  usePackageAssets();

  late _MockUseCase useCase;
  late int backs;

  setUpAll(() => registerFallbackValue(const GetPublicProfileParams('x')));

  setUp(() {
    useCase = _MockUseCase();
    backs = 0;
  });

  void answer(Either<Failure, PublicProfile> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  Future<PublicProfileBloc> pump(
    WidgetTester tester, {
    String locale = 'en',
    String userId = 'u-2',
  }) async {
    tester.view.physicalSize = const Size(600, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = PublicProfileBloc(userId, useCase)
      ..add(const PublicProfileEvent.started());
    // Closing inside the fake-async test zone is not awaited: it would hang.
    addTearDown(() => unawaited(bloc.close()));
    final currentUser = _MockCurrentUser();
    when(() => currentUser.userId).thenReturn('viewer-1');
    await tester.pumpWidget(
      RepositoryProvider<CurrentUserReader>.value(
        value: currentUser,
        child: BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            locale: Locale(locale),
            theme: DsTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientProfileLocalizations.delegate,
              DesignSystemLocalizations.delegate,
              SharedLocalizations.delegate,
            ],
            supportedLocales: ClientProfileLocalizations.supportedLocales,
            home: Scaffold(body: PublicProfileView(onBack: () => backs++)),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return bloc;
  }

  Finder text(String value) => find.text(value);

  List<String> shownTexts(WidgetTester tester) => tester
      .widgetList<Text>(find.byType(Text))
      .map((widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '')
      .where((value) => value.isNotEmpty)
      .toList();

  group('content', () {
    testWidgets('a person with no events: stats, tags, no reputation', (
      tester,
    ) async {
      answer(Right(publicProfile()));
      await pump(tester);

      expect(text('Aida Nur'), findsOneWidget);
      expect(text('Almaty · Less than a month in the app'), findsOneWidget);
      expect(text('Events created'), findsOneWidget);
      expect(text('Events attended'), findsOneWidget);
      expect(text('Attendance at hosted events'), findsNothing);
      expect(text('Cancellations in 90 days'), findsNothing);
      expect(text('Hiking'), findsOneWidget);
      expect(text('Chess'), findsOneWidget);
      expect(text('Russian'), findsOneWidget);
      expect(text('Kazakh'), findsOneWidget);
      expect(text('Commercial'), findsNothing);
      expect(text('AN'), findsOneWidget);
    });

    testWidgets('requests the profile of the given user id', (tester) async {
      answer(Right(publicProfile()));
      await pump(tester, userId: 'someone-else');

      verify(
        () => useCase(const GetPublicProfileParams('someone-else')),
      ).called(1);
    });

    testWidgets('never shows reliability, phone, age or location', (
      tester,
    ) async {
      answer(
        Right(
          publicProfile(
            months: 7,
            reputation: const PublicReputation(
              eventsHeld: 5,
              attendanceRatePercent: 75,
              cancellations90d: 2,
              forceMajeureCancellations90d: 1,
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.byType(ReliabilityCard), findsNothing);
      for (final value in shownTexts(tester)) {
        expect(value, isNot(contains(_private)), reason: value);
      }
    });

    testWidgets(
      'under 3 events: a dash with the note, no new-organizer label',
      (tester) async {
        answer(
          Right(
            publicProfile(
              reputation: const PublicReputation(
                eventsHeld: 1,
                cancellations90d: 0,
                forceMajeureCancellations90d: 0,
              ),
            ),
          ),
        );
        await pump(tester);

        expect(text('Attendance at hosted events'), findsOneWidget);
        expect(text('Shown after 3 events with attendance'), findsOneWidget);
        expect(text('—'), findsOneWidget);
        expect(find.textContaining('New organizer'), findsNothing);
      },
    );

    testWidgets('3 or more events: the rate and the cancellations', (
      tester,
    ) async {
      answer(
        Right(
          publicProfile(
            months: 5,
            reputation: const PublicReputation(
              eventsHeld: 4,
              attendanceRatePercent: 80,
              cancellations90d: 1,
              forceMajeureCancellations90d: 2,
            ),
          ),
        ),
      );
      await pump(tester);

      expect(text('80 %'), findsOneWidget);
      expect(text('Cancellations in 90 days'), findsOneWidget);
      expect(text('Force majeure: 2'), findsOneWidget);
      expect(text('Almaty · 5 months in the app'), findsOneWidget);
      expect(find.textContaining('Shown after 3 events'), findsNothing);
    });

    testWidgets('a Commercial profile carries the label', (tester) async {
      answer(Right(publicProfile(isCommercial: true)));
      await pump(tester);

      expect(text('Commercial'), findsOneWidget);
    });

    testWidgets('has Back and More (report) but no Edit or Settings', (
      tester,
    ) async {
      answer(Right(publicProfile()));
      await pump(tester);

      final header = tester.widget<ProfileHeader>(
        find.byType(ProfileHeader),
      );
      expect(header.view, ProfileView.other);
      expect(header.onMore, isNotNull);
      expect(header.onEdit, isNull);
      expect(header.onSettings, isNull);
      expect(header.onBack, isNotNull);

      header.onBack?.call();
      expect(backs, 1);
    });

    testWidgets('without an avatar nothing opens on tap', (tester) async {
      answer(Right(publicProfile()));
      await pump(tester);

      expect(
        tester.widget<ProfileHeader>(find.byType(ProfileHeader)).onAvatarTap,
        isNull,
      );
    });

    testWidgets('an avatar opens full screen with no action sheet', (
      tester,
    ) async {
      answer(
        Right(
          publicProfile(
            avatar: const PublicProfileImage(
              url: 'https://cdn.example.test/a.jpg',
              altText: 'Me',
            ),
          ),
        ),
      );
      await pump(tester);

      final header = tester.widget<ProfileHeader>(
        find.byType(ProfileHeader),
      );
      expect(header.onAvatarTap, isNotNull);
      unawaited(Future<void>(() => header.onAvatarTap?.call()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(DsImageViewer), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
    });
  });

  group('states', () {
    testWidgets('loading', (tester) async {
      final pending = Completer<Either<Failure, PublicProfile>>();
      when(() => useCase(any())).thenAnswer((_) => pending.future);
      await pump(tester);

      expect(text('Loading the profile'), findsOneWidget);
      expect(text('Aida Nur'), findsNothing);
    });

    testWidgets('blocked: Profile not available, Back, no Retry', (
      tester,
    ) async {
      answer(
        const Left(
          ProfileNotAvailableFailure(
            source: 'test',
            details: FailureDetails(
              statusCode: 404,
              errorCode: 'PROFILE_NOT_AVAILABLE',
            ),
          ),
        ),
      );
      await pump(tester);

      expect(text('Profile not available'), findsOneWidget);
      expect(text('Try again'), findsNothing);
      expect(text('Aida Nur'), findsNothing);

      await tester.tap(text('Back'));
      expect(backs, 1);
      // Not retried automatically.
      verify(() => useCase(any())).called(1);
    });

    testWidgets('deleted: Deleted user, no data, Back', (tester) async {
      answer(const Left(UserDeletedFailure(source: 'test')));
      await pump(tester);

      expect(text('Deleted user'), findsOneWidget);
      expect(text('Try again'), findsNothing);
      expect(find.byType(ProfileHeader), findsNothing);

      await tester.tap(text('Back'));
      expect(backs, 1);
      verify(() => useCase(any())).called(1);
    });

    testWidgets('offline offers Retry, which reloads', (tester) async {
      answer(const Left(NoConnectionFailure(source: 'test')));
      await pump(tester);

      expect(text('No connection'), findsOneWidget);

      answer(Right(publicProfile()));
      await tester.tap(text('Try again'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(text('Aida Nur'), findsOneWidget);
      expect(text('No connection'), findsNothing);
    });

    testWidgets('Retry keeps the error on screen with its button loading', (
      tester,
    ) async {
      answer(const Left(NoConnectionFailure(source: 'test')));
      await pump(tester);

      final pending = Completer<Either<Failure, PublicProfile>>();
      when(() => useCase(any())).thenAnswer((_) => pending.future);
      await tester.tap(text('Try again'));
      await tester.pump();

      expect(text('No connection'), findsOneWidget);
      final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
      expect(page.status, DsAnswerPageStatus.offline);
      expect(page.primaryActionLoading, isTrue);

      pending.complete(Right(publicProfile()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(text('Aida Nur'), findsOneWidget);
    });

    testWidgets('an error offers Retry and Back', (tester) async {
      answer(const Left(ServiceUnavailableFailure(source: 'test')));
      await pump(tester);

      expect(text('Could not load the profile'), findsOneWidget);
      expect(text('Try again'), findsOneWidget);
      expect(text('Back'), findsOneWidget);
      expect(text('Aida Nur'), findsNothing);
    });

    testWidgets('a malformed response offers Retry', (tester) async {
      answer(const Left(InvalidResponseFailure(source: 'test')));
      await pump(tester);

      expect(text('Try again'), findsOneWidget);
    });
  });

  group('words never used about a person (R10)', () {
    for (final MapEntry(key: locale, value: pattern) in _forbidden.entries) {
      testWidgets('no forbidden word is shown in $locale', (tester) async {
        answer(
          Right(
            publicProfile(
              isCommercial: true,
              months: 7,
              reputation: const PublicReputation(
                eventsHeld: 5,
                attendanceRatePercent: 75,
                cancellations90d: 2,
                forceMajeureCancellations90d: 1,
              ),
            ),
          ),
        );
        await pump(tester, locale: locale);

        final shown = shownTexts(tester);
        expect(shown, isNotEmpty);
        for (final value in shown) {
          expect(value, isNot(contains(pattern)), reason: value);
        }
      });

      test('the public-profile copy in $locale has no forbidden word', () {
        final arb = jsonDecode(
          clientProfileFile(
            'lib/l10n/client_profile_$locale.arb',
          ).readAsStringSync(),
        ) as Map<String, dynamic>;
        final copy = {
          for (final entry in arb.entries)
            if (entry.key.startsWith('publicProfile') && entry.value is String)
              entry.key: entry.value as String,
        };
        expect(copy, isNotEmpty);
        copy.forEach((key, value) {
          expect(value, isNot(contains(pattern)), reason: key);
        });
      });
    }

    for (final (locale, title) in [
      ('ru', 'Удалённый пользователь'),
      ('kk', 'Жойылған пайдаланушы'),
    ]) {
      testWidgets('the deleted-user copy is translated in $locale', (
        tester,
      ) async {
        answer(const Left(UserDeletedFailure(source: 'test')));
        await pump(tester, locale: locale);

        expect(text(title), findsOneWidget);
      });
    }
  });

  group('accessibility (NFR-06)', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      answer(Right(publicProfile()));
      await pump(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      answer(Right(publicProfile()));
      await pump(tester);
      tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}
