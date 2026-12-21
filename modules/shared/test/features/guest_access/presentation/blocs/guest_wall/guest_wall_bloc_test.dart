import 'dart:async';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/common/domain/failures/pending_intent_storage_failure.dart';
import 'package:shared/src/features/guest_access/presentation/blocs/guest_wall/guest_wall_bloc.dart';

class _MockSave extends Mock implements SavePendingIntentUseCase {}

const _destination = PendingDestination.tab(ClientMainTab.profile);

void main() {
  late _MockSave save;
  late GuestWallBloc bloc;

  setUpAll(() => registerFallbackValue(_destination));

  setUp(() {
    save = _MockSave();
    bloc = GuestWallBloc(save);
  });

  tearDown(() => bloc.close());

  Future<List<GuestWallState>> request(SignInMode mode) async {
    final states = <GuestWallState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(
      GuestWallEvent.signInRequested(destination: _destination, mode: mode),
    );
    await pumpEventQueue();
    await subscription.cancel();
    return states;
  }

  test('saves the destination, then reports it is done', () async {
    when(() => save(any())).thenAnswer((_) async => const Right(unit));

    final states = await request(SignInMode.register);

    verify(() => save(_destination)).called(1);
    expect(states.map((state) => state.status.isLoading), [true, false]);
    expect(states.last.status.isSuccess, isTrue);
    expect(states.last.mode, SignInMode.register);
  });

  test('a failed save never holds the sign-in flow back', () async {
    when(() => save(any())).thenAnswer(
      (_) async => const Left(PendingIntentStorageFailure(source: 'test')),
    );

    final states = await request(SignInMode.signIn);

    expect(states.last.status.isSuccess, isTrue);
    expect(states.last.mode, SignInMode.signIn);
  });

  test('a second request while one runs is ignored', () async {
    final gate = Completer<Either<Failure, Unit>>();
    when(() => save(any())).thenAnswer((_) => gate.future);

    bloc
      ..add(
        const GuestWallEvent.signInRequested(
          destination: _destination,
          mode: SignInMode.register,
        ),
      )
      ..add(
        const GuestWallEvent.signInRequested(
          destination: _destination,
          mode: SignInMode.signIn,
        ),
      );
    await pumpEventQueue();
    gate.complete(const Right(unit));
    await pumpEventQueue();

    verify(() => save(any())).called(1);
    expect(bloc.state.mode, SignInMode.register);
  });
}
