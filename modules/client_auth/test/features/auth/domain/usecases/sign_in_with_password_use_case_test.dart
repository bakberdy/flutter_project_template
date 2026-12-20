import 'package:client_auth/src/features/auth/data/storage/in_memory_registration_token_holder.dart';
import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_credentials_failure.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_password_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../support/auth_harness.dart';

void main() {
  setUpAll(AuthHarness.setUpAll);

  late MockPasswordAuthRepository repository;
  late MockAccountRestrictionHolder restrictionHolder;
  late RegistrationTokenHolder tokenHolder;
  late SignInWithPasswordUseCase useCase;

  setUp(() {
    repository = MockPasswordAuthRepository();
    restrictionHolder = MockAccountRestrictionHolder();
    tokenHolder = InMemoryRegistrationTokenHolder();
    useCase = SignInWithPasswordUseCase(
      repository,
      tokenHolder,
      restrictionHolder,
    );
  });

  const signedIn = SignedIn(userId: 'user-1', consentRequired: false);

  for (final credentials in const {
    'a blank username': PasswordCredentials(username: '  ', password: 'pass'),
    'an empty username': PasswordCredentials(username: '', password: 'pass'),
    'an empty password': PasswordCredentials(username: 'user', password: ''),
  }.entries) {
    test('${credentials.key} fails without a request', () async {
      final result = await useCase(credentials.value);

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<InvalidCredentialsFailure>(),
      );
      verifyNever(() => repository.signIn(any()));
    });
  }

  test('trims the username and keeps the password as typed', () async {
    when(() => repository.signIn(any()))
        .thenAnswer((_) async => const Right(signedIn));
    when(() => restrictionHolder.clear()).thenReturn(null);

    final result = await useCase(
      const PasswordCredentials(username: '  emilys ', password: ' pass '),
    );

    expect(result, const Right<Failure, SignInOutcome>(signedIn));
    verify(
      () => repository.signIn(
        const PasswordCredentials(username: 'emilys', password: ' pass '),
      ),
    ).called(1);
    verify(() => restrictionHolder.clear()).called(1);
  });

  test('holds the restriction of a restricted session', () async {
    const restriction = AccountRestriction(status: UserStatus.suspended);
    when(() => repository.signIn(any())).thenAnswer(
      (_) async => const Right(
        SignedIn(
          userId: 'user-1',
          consentRequired: false,
          restriction: restriction,
        ),
      ),
    );
    when(() => restrictionHolder.hold(any())).thenReturn(null);

    await useCase(
      const PasswordCredentials(username: 'user', password: 'pass'),
    );

    verify(() => restrictionHolder.hold(restriction)).called(1);
  });

  test('returns the failure of the repository as it is', () async {
    const failure = InvalidCredentialsFailure(source: 'test');
    when(() => repository.signIn(any()))
        .thenAnswer((_) async => const Left(failure));

    final result = await useCase(
      const PasswordCredentials(username: 'user', password: 'wrong'),
    );

    expect(result, const Left<Failure, SignInOutcome>(failure));
    verifyNever(() => restrictionHolder.clear());
  });

  test('does not print the password', () {
    const credentials = PasswordCredentials(
      username: 'user',
      password: 'secret',
    );

    expect(credentials.toString(), isNot(contains('secret')));
  });
}
