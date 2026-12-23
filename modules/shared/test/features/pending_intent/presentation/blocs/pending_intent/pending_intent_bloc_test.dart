import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/pending_intent/domain/entities/pending_resolution.dart';
import 'package:shared/src/features/pending_intent/domain/usecases/resolve_pending_intent_use_case.dart';
import 'package:shared/src/features/pending_intent/presentation/blocs/pending_intent/pending_intent_bloc.dart';

class _MockResolve extends Mock implements ResolvePendingIntentUseCase {}

final _user = User(
  id: 'user-1',
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

void main() {
  late _MockResolve resolve;
  late PendingIntentBloc bloc;

  setUpAll(() {
    registerFallbackValue(
      ResolvePendingIntentParams(user: _user, actionTypes: const {}),
    );
  });

  setUp(() {
    resolve = _MockResolve();
    bloc = PendingIntentBloc(resolve);
  });

  tearDown(() => bloc.close());

  Future<PendingIntentState> resume() {
    final settled = bloc.stream.firstWhere((state) => !state.status.isLoading);
    bloc.add(
      PendingIntentEvent.resumeRequested(
        user: _user,
        actionTypes: const {'compose'},
      ),
    );
    return settled;
  }

  test('passes the user and the known action types to the use case', () async {
    when(
      () => resolve(any()),
    ).thenAnswer((_) async => const Right(NoPendingResolution()));

    await resume();

    verify(
      () => resolve(
        ResolvePendingIntentParams(user: _user, actionTypes: const {'compose'}),
      ),
    ).called(1);
  });

  test('holds what the use case decided', () async {
    when(() => resolve(any())).thenAnswer(
      (_) async => const Right(
        ConfirmPendingAction(PendingAction(type: 'compose')),
      ),
    );

    final state = await resume();

    expect(state.status.isSuccess, isTrue);
    expect(
      state.resolution,
      const ConfirmPendingAction(PendingAction(type: 'compose')),
    );
  });

  test('a failure leaves no resolution', () async {
    when(() => resolve(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );

    final state = await resume();

    expect(state.status.isError, isTrue);
    expect(state.resolution, isNull);
  });
}
