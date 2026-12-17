import 'dart:async';

import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:client_profile/src/features/public_profile/domain/failures/profile_not_available_failure.dart';
import 'package:client_profile/src/features/public_profile/domain/usecases/get_public_profile_use_case.dart';
import 'package:client_profile/src/features/public_profile/presentation/blocs/public_profile/public_profile_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/public_profile_fixtures.dart';

class _MockUseCase extends Mock implements GetPublicProfileUseCase {}

void main() {
  late _MockUseCase useCase;

  setUpAll(() => registerFallbackValue(const GetPublicProfileParams('x')));

  setUp(() => useCase = _MockUseCase());

  PublicProfileBloc build() {
    final bloc = PublicProfileBloc('u-2', useCase);
    addTearDown(bloc.close);
    return bloc;
  }

  void answerWith(Either<Failure, PublicProfile> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  test(
    'asks the use case for its own user id: loading, then success',
    () async {
      answerWith(Right(publicProfile()));
      final bloc = build();
      final states = <PublicProfileState>[];
      bloc.stream.listen(states.add);

      bloc.add(const PublicProfileEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      expect(states.first.status.isLoading, isTrue);
      expect(bloc.state.profile, publicProfile());
      verify(() => useCase(const GetPublicProfileParams('u-2'))).called(1);
    },
  );

  test('a failure shows the error and Retry reloads', () async {
    answerWith(const Left(NoConnectionFailure(source: 'test')));
    final bloc = build()..add(const PublicProfileEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isError);
    expect(bloc.state.profile, isNull);

    answerWith(Right(publicProfile()));
    bloc.add(const PublicProfileEvent.retried());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    expect(bloc.state.profile, publicProfile());
    verify(() => useCase(any())).called(2);
  });

  test('a retry keeps the failure while it loads; success clears it', () async {
    answerWith(const Left(NoConnectionFailure(source: 'test')));
    final bloc = build()..add(const PublicProfileEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isError);

    final pending = Completer<Either<Failure, PublicProfile>>();
    when(() => useCase(any())).thenAnswer((_) => pending.future);
    bloc.add(const PublicProfileEvent.retried());
    await pumpEventQueue();
    expect(bloc.state.status.isLoading, isTrue);
    expect(bloc.state.failure, isA<NoConnectionFailure>());

    pending.complete(Right(publicProfile()));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    expect(bloc.state.failure, isNull);
  });

  test('a blocked profile is never shown stale', () async {
    answerWith(Right(publicProfile()));
    final bloc = build()..add(const PublicProfileEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    answerWith(const Left(ProfileNotAvailableFailure(source: 'test')));
    bloc.add(const PublicProfileEvent.retried());
    await bloc.stream.firstWhere((s) => s.status.isError);

    expect(bloc.state.profile, isNull);
  });

  test('a second request while one runs is dropped', () async {
    final pending = Completer<Either<Failure, PublicProfile>>();
    when(() => useCase(any())).thenAnswer((_) => pending.future);
    final bloc = build()
      ..add(const PublicProfileEvent.started())
      ..add(const PublicProfileEvent.retried());
    await Future<void>.delayed(Duration.zero);
    pending.complete(Right(publicProfile()));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    verify(() => useCase(any())).called(1);
  });
}
