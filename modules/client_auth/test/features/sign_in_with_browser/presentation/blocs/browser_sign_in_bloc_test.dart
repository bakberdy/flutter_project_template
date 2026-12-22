import 'dart:async';

import 'package:client_auth/src/features/sign_in_with_browser/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/usecases/sign_in_with_browser_use_case.dart';
import 'package:client_auth/src/features/sign_in_with_browser/presentation/blocs/browser_sign_in/browser_sign_in_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockSignIn extends Mock implements SignInWithBrowserUseCase {}

void main() {
  late _MockSignIn signIn;
  late BrowserSignInBloc bloc;

  setUp(() {
    signIn = _MockSignIn();
    bloc = BrowserSignInBloc(signIn);
    addTearDown(bloc.close);
  });

  /// The states that follow one press of a button.
  Future<List<BrowserSignInState>> press(SignInMode mode) async {
    final states = <BrowserSignInState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(BrowserSignInEvent.requested(mode));
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    return states;
  }

  void answer(Either<Failure, void> result) => when(
    () => signIn(SignInMode.register),
  ).thenAnswer((_) async => result);

  test(
    'the pressed button loads and the other one cannot be pressed',
    () async {
      answer(const Right(null));

      final states = await press(SignInMode.register);

      expect(states.first.registerButton, ButtonStatus.loading);
      expect(states.first.signInButton, ButtonStatus.disabled);
      expect(states.first.status, const StateStatus.loading());
      expect(
        states.last,
        const BrowserSignInState(
          status: StateStatus.success(),
          signInButton: ButtonStatus.disabled,
          registerButton: ButtonStatus.disabled,
        ),
      );
    },
  );

  test('closing the browser is not an error', () async {
    answer(const Left(BrowserSignInCancelledFailure(source: 'test')));

    final states = await press(SignInMode.register);

    expect(states.last, const BrowserSignInState());
  });

  test('a failure is kept for the screen', () async {
    const failure = NoBrowserFailure(source: 'test');
    answer(const Left(failure));

    final states = await press(SignInMode.register);

    expect(states.last.status, const StateStatus.error(failure));
    expect(states.last.registerButton, ButtonStatus.enabled);
    expect(states.last.signInButton, ButtonStatus.enabled);
  });

  test('a second press while the browser opens does nothing', () async {
    final browser = Completer<Either<Failure, void>>();
    when(
      () => signIn(SignInMode.register),
    ).thenAnswer((_) => browser.future);

    bloc
      ..add(const BrowserSignInEvent.requested(SignInMode.register))
      ..add(const BrowserSignInEvent.requested(SignInMode.register));
    await Future<void>.delayed(Duration.zero);
    browser.complete(const Right(null));
    await Future<void>.delayed(Duration.zero);

    verify(() => signIn(SignInMode.register)).called(1);
  });
}
