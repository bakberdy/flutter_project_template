import 'dart:async';

import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_password/domain/failures/change_password_failure.dart';
import 'package:client_auth/src/features/change_password/domain/usecases/change_password_use_case.dart';
import 'package:client_auth/src/features/change_password/presentation/blocs/change_password/change_password_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockChange extends Mock implements ChangePasswordUseCase {}

const _pressed = ChangePasswordEvent.requested(userId: 'user-1');

void main() {
  late _MockChange change;
  late ChangePasswordBloc bloc;

  setUp(() {
    change = _MockChange();
    bloc = ChangePasswordBloc(change);
    addTearDown(bloc.close);
  });

  /// The states that follow one press of the button.
  Future<List<ChangePasswordState>> press(
    Either<Failure, void> result,
  ) async {
    when(() => change('user-1')).thenAnswer((_) async => result);
    final states = <ChangePasswordState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(_pressed);
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    return states;
  }

  test('the button loads until the change is made', () async {
    expect(await press(const Right(null)), const [
      ChangePasswordState(
        status: StateStatus.loading(),
        continueButton: ButtonStatus.loading,
      ),
      ChangePasswordState(status: StateStatus.success()),
    ]);
  });

  test('closing the browser is not an error', () async {
    final states = await press(
      const Left(BrowserSignInCancelledFailure(source: 'test')),
    );

    expect(states.last, const ChangePasswordState());
  });

  test('a failure is kept for the screen, and the button is back', () async {
    const failure = AnotherAccountChangedFailure(source: 'test');

    final states = await press(const Left(failure));

    expect(
      states.last,
      const ChangePasswordState(status: StateStatus.error(failure)),
    );
  });

  test('a second press while the browser opens does nothing', () async {
    final browser = Completer<Either<Failure, void>>();
    when(() => change('user-1')).thenAnswer((_) => browser.future);

    bloc
      ..add(_pressed)
      ..add(_pressed);
    await Future<void>.delayed(Duration.zero);
    browser.complete(const Right(null));
    await Future<void>.delayed(Duration.zero);

    verify(() => change('user-1')).called(1);
  });
}
