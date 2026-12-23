import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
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
import '../support/own_profile_fixtures.dart';

class _MockUseCase extends Mock implements GetOwnProfileUseCase {}

class _MockStackRouter extends Mock implements StackRouter {}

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
    testWidgets('shows the name of the owner', (tester) async {
      answer(Right(profile()));
      await pump(tester);

      expect(text('Aida Nur'), findsOneWidget);
    });

    testWidgets('shows a picture with an https address', (tester) async {
      answer(Right(profile(avatarUrl: 'https://cdn.example.test/a.jpg')));
      await pump(tester);

      expect(tester.widget<DsAvatar>(find.byType(DsAvatar)).image, isNotNull);
    });

    for (final address in const [
      'http://cdn.example.test/a.jpg',
      'file:///data/avatar.jpg',
    ]) {
      testWidgets('shows the initials for $address', (tester) async {
        answer(Right(profile(avatarUrl: address)));
        await pump(tester);

        expect(tester.widget<DsAvatar>(find.byType(DsAvatar)).image, isNull);
        expect(text('AN'), findsOneWidget);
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

  group('accessibility', () {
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
