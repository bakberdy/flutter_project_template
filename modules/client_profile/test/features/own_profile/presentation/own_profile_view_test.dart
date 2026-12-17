import 'dart:async';
import 'dart:convert';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_appeal_status.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability_restriction.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reputation.dart';
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/helpers/own_profile_presentation_x.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_skeleton.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_view.dart';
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
import '../support/own_profile_fixtures.dart';

class _MockUseCase extends Mock implements GetOwnProfileUseCase {}

class _MockStackRouter extends Mock implements StackRouter {}

/// Words the product never uses about a person (BRQ-02 R10).
final _forbidden = {
  'en': RegExp('verif|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|проверк|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

final _since = DateTime.utc(2026, 11, 3);

void main() {
  usePackageAssets();

  late _MockUseCase useCase;
  late _MockStackRouter router;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    useCase = _MockUseCase();
    router = _MockStackRouter();
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
  });

  void answer(Either<Failure, OwnProfile> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  Future<OwnProfileBloc> pump(
    WidgetTester tester, {
    String locale = 'en',
  }) async {
    tester.view.physicalSize = const Size(600, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = OwnProfileBloc(useCase, OwnProfileChanges())
      ..add(const OwnProfileEvent.started());
    // Closing inside the fake-async test zone is not awaited: it would hang.
    addTearDown(() => unawaited(bloc.close()));
    await tester.pumpWidget(
      StackRouterScope(
        controller: router,
        stateHash: 0,
        child: BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            locale: Locale(locale),
            theme: DsTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientProfileLocalizations.delegate,
              SharedLocalizations.delegate,
            ],
            supportedLocales: ClientProfileLocalizations.supportedLocales,
            home: const Scaffold(
              body: SingleChildScrollView(child: OwnProfileView()),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return bloc;
  }

  Finder text(String value) => find.text(value);

  group('content', () {
    testWidgets('a new user: stats, no reputation, reliability as a dash', (
      tester,
    ) async {
      answer(Right(profile()));
      await pump(tester);

      expect(text('Aida Nur'), findsOneWidget);
      expect(text('Almaty · Less than a month in the app'), findsOneWidget);
      expect(text('Events created'), findsOneWidget);
      expect(text('Events attended'), findsOneWidget);
      expect(text('Attendance at your events'), findsNothing);
      expect(text('Cancellations in 90 days'), findsNothing);
      expect(text('Your reliability'), findsOneWidget);
      expect(text('—'), findsOneWidget);
      expect(
        text('Shown after 5 confirmations. Only you see this.'),
        findsOneWidget,
      );
      expect(text('Hiking'), findsOneWidget);
      expect(text('Chess'), findsOneWidget);
      expect(text('Russian'), findsOneWidget);
      expect(text('Kazakh'), findsOneWidget);
      expect(text('Commercial'), findsNothing);
      // No avatar: the initials of the name.
      expect(text('AN'), findsOneWidget);
    });

    testWidgets(
      'under 3 events: a dash with the note, no new-organizer label',
      (
        tester,
      ) async {
        answer(
          Right(
            profile(
              reputation: const OwnReputation(
                eventsHeld: 1,
                cancellations90d: 0,
                forceMajeureCancellations90d: 0,
              ),
            ),
          ),
        );
        await pump(tester);

        expect(text('Attendance at your events'), findsOneWidget);
        expect(text('Shown after 3 events with attendance'), findsOneWidget);
        expect(find.textContaining('New organizer'), findsNothing);
        // The rate and the reliability both show a dash.
        expect(text('—'), findsNWidgets(2));
      },
    );

    testWidgets('3 or more events: the rate and the cancellations', (
      tester,
    ) async {
      answer(
        Right(
          profile(
            months: 5,
            reputation: const OwnReputation(
              eventsHeld: 4,
              attendanceRatePercent: 80,
              cancellations90d: 1,
              forceMajeureCancellations90d: 2,
            ),
          ),
        ),
      );
      await pump(tester);

      expect(text('80\u00a0%'), findsOneWidget);
      expect(text('Cancellations in 90 days'), findsOneWidget);
      expect(text('1'), findsOneWidget);
      expect(text('Force majeure: 2'), findsOneWidget);
      expect(text('Almaty · 5 months in the app'), findsOneWidget);
      expect(find.textContaining('Shown after 3 events'), findsNothing);
    });

    testWidgets('reliability with a value shows it and what it rests on', (
      tester,
    ) async {
      answer(
        Right(
          profile(
            reliability: const OwnReliability(
              percent: 90,
              confirmationsCounted: 10,
            ),
          ),
        ),
      );
      await pump(tester);

      expect(text('90\u00a0%'), findsOneWidget);
      expect(
        text('Based on 10 confirmed events. Only you see this.'),
        findsOneWidget,
      );
    });

    testWidgets('a Commercial profile carries the label', (tester) async {
      answer(Right(profile(isCommercial: true)));
      await pump(tester);

      expect(text('Commercial'), findsOneWidget);
    });
  });

  group('restricted reliability', () {
    testWidgets(
      'shows the reason, the date and Appeal, which opens the appeal',
      (
        tester,
      ) async {
        answer(Right(profile(reliability: restricted())));
        await pump(tester);

        expect(
          find.textContaining('Attendance 40 % is below 60 %.'),
          findsOneWidget,
        );
        expect(find.textContaining('Restriction since'), findsOneWidget);
        expect(text('40\u00a0%'), findsOneWidget);

        await tester.tap(text('Appeal'));
        await tester.pump();

        verify(
          () => router.pushPath<Object?>(
            ClientSafetyPaths.appealOf(
              'decision-1',
              subject: AppealSubject.automatedDecision.name,
            ),
          ),
        ).called(1);
      },
    );

    for (final (status, expected) in [
      (OwnAppealStatus.underReview, 'Your appeal is under review'),
      (OwnAppealStatus.upheld, 'Appeal upheld'),
      (OwnAppealStatus.rejected, 'Appeal rejected'),
    ]) {
      testWidgets('an appeal $status shows its status, not the action', (
        tester,
      ) async {
        answer(Right(profile(reliability: restricted(appeal: status))));
        await pump(tester);

        expect(find.textContaining(expected), findsOneWidget);
        expect(text('Appeal'), findsNothing);
      });
    }
  });

  group('display guards', () {
    testWidgets('a negative month count reads as less than a month', (
      tester,
    ) async {
      answer(Right(profile(months: -1)));
      await pump(tester);

      expect(text('Almaty · Less than a month in the app'), findsOneWidget);
    });

    testWidgets('a percent outside 0..100 is clamped', (tester) async {
      answer(
        Right(
          profile(
            reliability: const OwnReliability(
              percent: 130,
              confirmationsCounted: 10,
            ),
          ),
        ),
      );
      await pump(tester);

      expect(text('100\u00a0%'), findsOneWidget);
    });

    testWidgets('a blank restriction reason adds no empty line', (
      tester,
    ) async {
      answer(
        Right(
          profile(
            reliability: OwnReliability(
              percent: 40,
              confirmationsCounted: 6,
              restriction: OwnReliabilityRestriction(
                since: _since,
                reason: '  ',
                decisionId: 'd',
              ),
            ),
          ),
        ),
      );
      await pump(tester);

      final description = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .firstWhere((t) => t.startsWith('Restriction since'));
      expect(description, isNot(contains('\n')));
    });

    test('the meter floors: 95 % is not full', () {
      expect(ownReliabilityMeterValue(95), 9);
      expect(ownReliabilityMeterValue(100), 10);
      expect(ownReliabilityMeterValue(130), 10);
      expect(ownReliabilityMeterValue(-5), 0);
    });
  });

  group('plural forms', () {
    const ru = {
      1: '1 месяц',
      2: '2 месяца',
      5: '5 месяцев',
      11: '11 месяцев',
      21: '21 месяц',
    };
    for (final MapEntry(key: months, value: expected) in ru.entries) {
      testWidgets('ru: $months months', (tester) async {
        answer(Right(profile(months: months)));
        await pump(tester, locale: 'ru');

        expect(find.textContaining('$expected в приложении'), findsOneWidget);
      });
    }

    for (final months in [1, 2, 5, 11, 21]) {
      testWidgets('kk: $months months', (tester) async {
        answer(Right(profile(months: months)));
        await pump(tester, locale: 'kk');

        expect(find.textContaining('Қолданбада $months ай'), findsOneWidget);
      });
    }

    // At most 10 confirmations are counted, so 11 and 21 cannot occur.
    const ruEvents = {
      1: 'На основе 1 подтверждённой встречи',
      2: 'На основе 2 подтверждённых встреч',
      5: 'На основе 5 подтверждённых встреч',
      10: 'На основе 10 подтверждённых встреч',
    };
    for (final MapEntry(key: count, value: expected) in ruEvents.entries) {
      testWidgets('ru: $count confirmed events', (tester) async {
        answer(
          Right(
            profile(
              reliability: OwnReliability(
                percent: 90,
                confirmationsCounted: count,
              ),
            ),
          ),
        );
        await pump(tester, locale: 'ru');

        expect(find.textContaining(expected), findsOneWidget);
      });
    }

    for (final count in [1, 2, 5, 10]) {
      testWidgets('kk: $count confirmed events', (tester) async {
        answer(
          Right(
            profile(
              reliability: OwnReliability(
                percent: 90,
                confirmationsCounted: count,
              ),
            ),
          ),
        );
        await pump(tester, locale: 'kk');

        expect(
          find.textContaining('$count расталған кездесу негізінде'),
          findsOneWidget,
        );
      });
    }
  });

  group('refresh', () {
    testWidgets('dispatches retried and completes when loading ends', (
      tester,
    ) async {
      answer(Right(profile()));
      final bloc = await pump(tester);
      clearInteractions(useCase);
      late BuildContext context;
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );

      var done = false;
      unawaited(OwnProfileView.refresh(context).then((_) => done = true));
      await tester.pump();
      await tester.pump();

      expect(done, isTrue);
      verify(() => useCase(any())).called(1);
    });

    testWidgets('a bloc closed mid-refresh ends the wait without throwing', (
      tester,
    ) async {
      final pending = Completer<Either<Failure, OwnProfile>>();
      when(() => useCase(any())).thenAnswer((_) => pending.future);
      final bloc = OwnProfileBloc(useCase, OwnProfileChanges());
      late BuildContext context;
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );

      Object? error;
      var done = false;
      unawaited(
        OwnProfileView.refresh(context).then((_) => done = true).onError((
          Object e,
          _,
        ) {
          error = e;
          return false;
        }),
      );
      await tester.pump();
      unawaited(bloc.close());
      // The request in flight ends, then the closed bloc's stream ends.
      pending.complete(const Left(NoConnectionFailure(source: 'test')));
      await tester.pump();
      await tester.pump();

      expect(error, isNull);
      expect(done, isTrue);
    });

    testWidgets('a failed refresh of a loaded profile shows the failure', (
      tester,
    ) async {
      answer(Right(profile()));
      final bloc = await pump(tester);

      answer(const Left(ServiceUnavailableFailure(source: 'test')));
      bloc.add(const OwnProfileEvent.retried());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // The profile stays and the failure is told.
      expect(text('Aida Nur'), findsOneWidget);
      expect(
        find.text('The service is temporarily unavailable. Try again later.'),
        findsOneWidget,
      );
    });
  });

  group('states', () {
    testWidgets('loading', (tester) async {
      final pending = Completer<Either<Failure, OwnProfile>>();
      when(() => useCase(any())).thenAnswer((_) => pending.future);
      await pump(tester);

      expect(find.byType(OwnProfileSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel('Loading your profile'), findsOneWidget);
      expect(text('Aida Nur'), findsNothing);
    });

    testWidgets('offline offers Retry, which reloads', (tester) async {
      answer(const Left(NoConnectionFailure(source: 'test')));
      await pump(tester);

      expect(text('No connection'), findsOneWidget);

      answer(Right(profile()));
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

      final pending = Completer<Either<Failure, OwnProfile>>();
      when(() => useCase(any())).thenAnswer((_) => pending.future);
      await tester.tap(text('Try again'));
      await tester.pump();

      expect(text('No connection'), findsOneWidget);
      final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
      expect(page.status, DsAnswerPageStatus.offline);
      expect(page.primaryActionLoading, isTrue);

      pending.complete(Right(profile()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(text('Aida Nur'), findsOneWidget);
    });

    testWidgets('an error offers Retry', (tester) async {
      answer(const Left(ServiceUnavailableFailure(source: 'test')));
      await pump(tester);

      expect(text('Could not load your profile'), findsOneWidget);
      expect(text('Try again'), findsOneWidget);
      expect(text('Aida Nur'), findsNothing);
    });
  });

  group('words never used about a person (R10)', () {
    for (final MapEntry(key: locale, value: pattern) in _forbidden.entries) {
      testWidgets('no forbidden word is shown in $locale', (tester) async {
        answer(
          Right(
            profile(
              isCommercial: true,
              months: 7,
              reputation: const OwnReputation(
                eventsHeld: 5,
                attendanceRatePercent: 75,
                cancellations90d: 2,
                forceMajeureCancellations90d: 1,
              ),
              reliability: restricted(appeal: OwnAppealStatus.underReview),
            ),
          ),
        );
        await pump(tester, locale: locale);

        final shown = tester
            .widgetList<Text>(find.byType(Text))
            .map(
              (widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '',
            )
            .where((value) => value.isNotEmpty)
            .toList();
        expect(shown, isNotEmpty);
        for (final value in shown) {
          expect(value, isNot(contains(pattern)), reason: value);
        }
      });
    }

    for (final MapEntry(key: locale, value: pattern) in _forbidden.entries) {
      test('the own-profile copy in $locale has no forbidden word', () {
        final arb = jsonDecode(
          clientProfileFile(
            'lib/l10n/client_profile_$locale.arb',
          ).readAsStringSync(),
        ) as Map<String, dynamic>;
        final copy = {
          for (final entry in arb.entries)
            if (entry.key.startsWith('own') && entry.value is String)
              entry.key: entry.value as String,
        };
        expect(copy, isNotEmpty);
        copy.forEach((key, value) {
          expect(value, isNot(contains(pattern)), reason: key);
        });
      });
    }
  });

  group('accessibility (NFR-06)', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      answer(Right(profile()));
      await pump(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      answer(Right(profile()));
      await pump(tester);
      tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}
