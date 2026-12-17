import 'dart:async';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/commercial/data/api/commercial_api.dart';
import 'package:client_profile/src/features/commercial/data/datasources/commercial_remote_data_source.dart';
import 'package:client_profile/src/features/commercial/data/repositories/commercial_repository_impl.dart';
import 'package:client_profile/src/features/commercial/domain/failures/commercial_set_by_moderator_failure.dart';
import 'package:client_profile/src/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:client_profile/src/features/commercial/domain/usecases/set_commercial_status_use_case.dart';
import 'package:client_profile/src/features/commercial/presentation/blocs/commercial/commercial_bloc.dart';
import 'package:client_profile/src/features/commercial/presentation/widgets/commercial_status_group.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../design_system/test/support/package_assets.dart';

class _MockRemote extends Mock implements CommercialRemoteDataSource {}

class _MockRepo extends Mock implements CommercialRepository {}

class _MockSet extends Mock implements SetCommercialStatusUseCase {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

DioException _backend(int status, String code) {
  final request = RequestOptions(path: '/v1/users/me/commercial');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: <String, dynamic>{
        'message': 'x',
        'code': status,
        'details': <String, dynamic>{'status_code': status, 'error_code': code},
      },
    ),
  );
}

void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(const CommercialEvent.changed(isCommercial: true));
  });

  group('CommercialRepositoryImpl', () {
    late _MockRemote remote;
    late CommercialRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = CommercialRepositoryImpl(remote);
    });

    test('sends the value', () async {
      when(
        () => remote.set(isCommercial: any(named: 'isCommercial')),
      ).thenAnswer((_) async {});

      final result = await repository.set(isCommercial: true);

      expect(result.isRight(), isTrue);
      verify(() => remote.set(isCommercial: true)).called(1);
    });

    test('a moderator label maps to its typed failure (Q-USERS-3)', () async {
      when(
        () => remote.set(isCommercial: any(named: 'isCommercial')),
      ).thenThrow(_backend(409, 'COMMERCIAL_SET_BY_MODERATOR'));

      final failure = (await repository.set(isCommercial: false))
          .swap()
          .toOption()
          .toNullable();

      expect(failure, isA<CommercialSetByModeratorFailure>());
    });

    test('another failure stays generic', () async {
      when(
        () => remote.set(isCommercial: any(named: 'isCommercial')),
      ).thenThrow(_backend(409, 'OTHER'));

      final failure = (await repository.set(isCommercial: false))
          .swap()
          .toOption()
          .toNullable();

      expect(failure, isNot(isA<CommercialSetByModeratorFailure>()));
    });

    test('the request body is the contract one', () {
      expect(
        const UserCommercialRequest(isCommercial: true).toJson(),
        {'is_commercial': true},
      );
    });
  });

  group('SetCommercialStatusUseCase', () {
    late _MockRepo repo;
    late OwnProfileChanges changes;
    late int notified;

    setUp(() {
      repo = _MockRepo();
      changes = OwnProfileChanges();
      notified = 0;
      changes.stream.listen((_) => notified++);
      final analytics = _MockAnalyticsProvider();
      when(() => analytics.track(any())).thenAnswer((_) async {});
      Analytics.initialize([analytics]);
    });

    tearDown(() => Analytics.initialize([]));

    test('a saved change tells the own profile', () async {
      when(
        () => repo.set(isCommercial: any(named: 'isCommercial')),
      ).thenAnswer((_) async => const Right(unit));

      final result = await SetCommercialStatusUseCase(repo, changes)(true);

      expect(result.isRight(), isTrue);
      expect(notified, 1);
    });

    test('a failure tells nothing', () async {
      when(
        () => repo.set(isCommercial: any(named: 'isCommercial')),
      ).thenAnswer(
        (_) async => const Left(CommercialSetByModeratorFailure(source: 't')),
      );

      final result = await SetCommercialStatusUseCase(repo, changes)(false);

      expect(result.isLeft(), isTrue);
      expect(notified, 0);
    });
  });

  group('CommercialBloc', () {
    test('saves, shows the value meanwhile, then clears', () async {
      final set = _MockSet();
      when(() => set(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return const Right(unit);
      });
      final bloc = CommercialBloc(set);
      addTearDown(bloc.close);
      final states = <CommercialState>[];
      bloc.stream.listen(states.add);

      bloc.add(const CommercialEvent.changed(isCommercial: true));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(states.first.saving, isTrue);
      expect(bloc.state.saving, isNull);
      expect(bloc.state.failureSerial, 0);
    });

    test('a failure is kept once', () async {
      final set = _MockSet();
      when(() => set(any())).thenAnswer(
        (_) async => const Left(CommercialSetByModeratorFailure(source: 't')),
      );
      final bloc = CommercialBloc(set);
      addTearDown(bloc.close);

      bloc.add(const CommercialEvent.changed(isCommercial: false));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.failure, isA<CommercialSetByModeratorFailure>());
      expect(bloc.state.failureSerial, 1);
    });
  });

  group('CommercialStatusGroup', () {
    late CommercialBloc bloc;
    late StreamController<CommercialState> states;

    Future<void> pump(
      WidgetTester tester, {
      required bool isCommercial,
      required bool setByModerator,
      String locale = 'en',
    }) async {
      tester.view.physicalSize = const Size(600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          theme: DsTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ClientProfileLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: ClientProfileLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<CommercialBloc>.value(
              value: bloc,
              child: CommercialStatusGroup(
                isCommercial: isCommercial,
                setByModerator: setByModerator,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    setUp(() {
      bloc = _MockBloc();
      states = StreamController<CommercialState>.broadcast();
      when(() => bloc.state).thenReturn(const CommercialState());
      when(() => bloc.stream).thenAnswer((_) => states.stream);
      when(() => bloc.add(any())).thenReturn(null);
      when(bloc.close).thenAnswer((_) async {});
    });

    tearDown(() => states.close());

    testWidgets(
      'explains when the label is mandatory, claims no check (R9, R10)',
      (
        tester,
      ) async {
        await pump(tester, isCommercial: false, setByModerator: false);

        expect(find.text('I organize commercially'), findsOneWidget);
        expect(find.textContaining('mandatory'), findsOneWidget);
        expect(find.textContaining('own declaration'), findsOneWidget);
        expect(find.textContaining(RegExp('verif|checked|safe')), findsNothing);
      },
    );

    testWidgets('turning it on asks to save it', (tester) async {
      await pump(tester, isCommercial: false, setByModerator: false);

      await tester.tap(find.byType(DsSwitch));
      await tester.pump();

      expect(
        verify(() => bloc.add(captureAny())).captured.single,
        const CommercialEvent.changed(isCommercial: true),
      );
    });

    testWidgets('a moderator label cannot be turned off and says why', (
      tester,
    ) async {
      await pump(tester, isCommercial: true, setByModerator: true);

      expect(
        find.textContaining('A moderator set the Commercial label'),
        findsOneWidget,
      );
      await tester.tap(find.byType(DsSwitch), warnIfMissed: false);
      await tester.pump();
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('a refused change shows the localized reason', (tester) async {
      await pump(tester, isCommercial: true, setByModerator: false);

      const failed = CommercialState(
        failure: CommercialSetByModeratorFailure(source: 't'),
        failureSerial: 1,
      );
      when(() => bloc.state).thenReturn(failed);
      states.add(failed);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.text(
          'A moderator set the Commercial label on your profile, '
          'so you cannot turn it off.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('ru and kk are complete', (tester) async {
      for (final (locale, title) in [
        ('ru', 'Я организую на коммерческой основе'),
        ('kk', 'Мен коммерциялық негізде ұйымдастырамын'),
      ]) {
        await pump(
          tester,
          isCommercial: false,
          setByModerator: false,
          locale: locale,
        );
        expect(find.text(title), findsOneWidget);
      }
    });
  });
}

class _MockBloc extends Mock implements CommercialBloc {}
