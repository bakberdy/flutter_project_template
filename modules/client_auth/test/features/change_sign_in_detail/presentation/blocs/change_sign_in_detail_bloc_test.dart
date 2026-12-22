import 'dart:async';

import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/failures/change_sign_in_detail_failure.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/usecases/change_sign_in_detail_use_case.dart';
import 'package:client_auth/src/features/change_sign_in_detail/presentation/blocs/change_sign_in_detail/change_sign_in_detail_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockChange extends Mock implements ChangeSignInDetailUseCase {}

const _pressed = ChangeSignInDetailEvent.requested(
  SignInDetail.password,
  userId: 'user-1',
);
const _params = ChangeSignInDetailParams(
  detail: SignInDetail.password,
  userId: 'user-1',
);

void main() {
  late _MockChange change;
  late ChangeSignInDetailBloc bloc;

  setUp(() {
    change = _MockChange();
    bloc = ChangeSignInDetailBloc(change);
    addTearDown(bloc.close);
  });

  /// The states that follow one press of the button.
  Future<List<ChangeSignInDetailState>> press(
    Either<Failure, void> result,
  ) async {
    when(() => change(_params)).thenAnswer((_) async => result);
    final states = <ChangeSignInDetailState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(_pressed);
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    return states;
  }

  test('the button loads until the change is made', () async {
    expect(await press(const Right(null)), const [
      ChangeSignInDetailState(
        status: StateStatus.loading(),
        continueButton: ButtonStatus.loading,
      ),
      ChangeSignInDetailState(status: StateStatus.success()),
    ]);
  });

  test('closing the browser is not an error', () async {
    final states = await press(
      const Left(BrowserSignInCancelledFailure(source: 'test')),
    );

    expect(states.last, const ChangeSignInDetailState());
  });

  test('a failure is kept for the screen, and the button is back', () async {
    const failure = AnotherAccountChangedFailure(source: 'test');

    final states = await press(const Left(failure));

    expect(
      states.last,
      const ChangeSignInDetailState(status: StateStatus.error(failure)),
    );
  });

  test('a second press while the browser opens does nothing', () async {
    final browser = Completer<Either<Failure, void>>();
    when(() => change(_params)).thenAnswer((_) => browser.future);

    bloc
      ..add(_pressed)
      ..add(_pressed);
    await Future<void>.delayed(Duration.zero);
    browser.complete(const Right(null));
    await Future<void>.delayed(Duration.zero);

    verify(() => change(_params)).called(1);
  });
}
