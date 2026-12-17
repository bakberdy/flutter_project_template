import 'dart:async';

import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/own_profile_fixtures.dart';

class _MockUseCase extends Mock implements GetOwnProfileUseCase {}

void main() {
  late _MockUseCase useCase;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() => useCase = _MockUseCase());

  OwnProfileBloc build() {
    final bloc = OwnProfileBloc(useCase, OwnProfileChanges());
    addTearDown(bloc.close);
    return bloc;
  }

  void answerWith(Either<Failure, OwnProfile> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  test('loads the profile: loading, then success', () async {
    answerWith(Right(profile()));
    final bloc = build();
    final states = <OwnProfileState>[];
    bloc.stream.listen(states.add);

    bloc.add(const OwnProfileEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    expect(states.first.status.isLoading, isTrue);
    expect(bloc.state.profile, profile());
  });

  test('a saved edit loads the profile again (Story 102.3, D2)', () async {
    answerWith(Right(profile()));
    final changes = OwnProfileChanges();
    final bloc = OwnProfileBloc(useCase, changes);
    addTearDown(bloc.close);
    bloc.add(const OwnProfileEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    changes.notify();
    await pumpEventQueue();

    verify(() => useCase(any())).called(2);
  });

  test('a failure shows the error and Retry reloads', () async {
    answerWith(const Left(NoConnectionFailure(source: 'test')));
    final bloc = build()..add(const OwnProfileEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isError);
    expect(bloc.state.profile, isNull);

    answerWith(Right(profile()));
    bloc.add(const OwnProfileEvent.retried());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    expect(bloc.state.profile, profile());
    verify(() => useCase(any())).called(2);
  });

  test('a retry keeps the failure while it loads; success clears it', () async {
    answerWith(const Left(NoConnectionFailure(source: 'test')));
    final bloc = build()..add(const OwnProfileEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isError);

    final pending = Completer<Either<Failure, OwnProfile>>();
    when(() => useCase(any())).thenAnswer((_) => pending.future);
    bloc.add(const OwnProfileEvent.retried());
    await pumpEventQueue();
    expect(bloc.state.status.isLoading, isTrue);
    expect(bloc.state.failure, isA<NoConnectionFailure>());

    pending.complete(Right(profile()));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    expect(bloc.state.failure, isNull);
  });

  test('a failed refresh keeps the profile that is on screen', () async {
    answerWith(Right(profile()));
    final bloc = build()..add(const OwnProfileEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    answerWith(const Left(ServiceUnavailableFailure(source: 'test')));
    bloc.add(const OwnProfileEvent.retried());
    await bloc.stream.firstWhere((s) => s.status.isError);

    expect(bloc.state.profile, profile());
  });

  test('a request while one runs is dropped', () async {
    final pending = Completer<Either<Failure, OwnProfile>>();
    when(() => useCase(any())).thenAnswer((_) => pending.future);
    final bloc = build()
      ..add(const OwnProfileEvent.started())
      ..add(const OwnProfileEvent.retried());
    await Future<void>.delayed(Duration.zero);
    pending.complete(Right(profile()));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    verify(() => useCase(any())).called(1);
  });

  test('a new language is not dropped while a load runs, whose answer is '
      '(BRQ-14 AC2)', () async {
    final old = Completer<Either<Failure, OwnProfile>>();
    when(() => useCase(any())).thenAnswer((_) => old.future);
    final bloc = build()..add(const OwnProfileEvent.started());
    await pumpEventQueue();

    answerWith(Right(profile()));
    bloc.add(const OwnProfileEvent.languageChanged());
    await pumpEventQueue();
    old.complete(const Left(NoConnectionFailure(source: 'old')));
    await pumpEventQueue();

    expect(bloc.state.status.isSuccess, isTrue);
    expect(bloc.state.profile, profile());
    verify(() => useCase(any())).called(2);
  });
}
