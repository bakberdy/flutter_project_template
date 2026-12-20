import 'dart:async';

import 'package:client_auth/src/features/auth/data/storage/in_memory_registration_token_holder.dart';
import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_credentials_failure.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_password_use_case.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_password/auth_password_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/auth_harness.dart';

void main() {
  setUpAll(AuthHarness.setUpAll);

  const credentials = PasswordCredentials(username: 'user', password: 'pass');
  const signedIn = SignedIn(userId: 'user-1', consentRequired: false);

  late MockPasswordAuthRepository repository;
  late AuthPasswordBloc bloc;

  setUp(() {
    repository = MockPasswordAuthRepository();
    final restrictionHolder = MockAccountRestrictionHolder();
    when(restrictionHolder.clear).thenReturn(null);
    bloc = AuthPasswordBloc(
      SignInWithPasswordUseCase(
        repository,
        InMemoryRegistrationTokenHolder(),
        restrictionHolder,
      ),
    );
  });

  tearDown(() => bloc.close());

  test('a sign-in ends in success with the outcome', () async {
    when(() => repository.signIn(any()))
        .thenAnswer((_) async => const Right(signedIn));

    bloc.add(const AuthPasswordEvent.submitted(credentials));
    await pumpEventQueue();

    expect(bloc.state.status, const StateStatus.success());
    expect(bloc.state.outcome, signedIn);
  });

  test('a refused sign-in is an error, and editing clears it', () async {
    const failure = InvalidCredentialsFailure(source: 'test');
    when(() => repository.signIn(any()))
        .thenAnswer((_) async => const Left(failure));

    bloc.add(const AuthPasswordEvent.submitted(credentials));
    await pumpEventQueue();
    expect(bloc.state.status, const StateStatus.error(failure));

    bloc.add(const AuthPasswordEvent.edited());
    await pumpEventQueue();
    expect(bloc.state.status, const StateStatus.initial());
  });

  test('ignores a second tap while signing in', () async {
    final pending = Completer<Either<Failure, SignInOutcome>>();
    when(() => repository.signIn(any())).thenAnswer((_) => pending.future);

    bloc
      ..add(const AuthPasswordEvent.submitted(credentials))
      ..add(const AuthPasswordEvent.submitted(credentials));
    await pumpEventQueue();
    pending.complete(const Right(signedIn));
    await pumpEventQueue();

    verify(() => repository.signIn(any())).called(1);
  });

  test('ignores a tap once signed in', () async {
    when(() => repository.signIn(any()))
        .thenAnswer((_) async => const Right(signedIn));

    bloc.add(const AuthPasswordEvent.submitted(credentials));
    await pumpEventQueue();
    bloc.add(const AuthPasswordEvent.submitted(credentials));
    await pumpEventQueue();

    verify(() => repository.signIn(any())).called(1);
  });
}
