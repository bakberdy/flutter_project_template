import 'dart:async';

import 'package:client_auth/src/features/phone_verification/domain/entities/phone_verification_check.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/check_phone_verified_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockUsers extends Mock implements UserRepository {}

void main() {
  late _MockUsers users;
  late StreamController<CurrentUserState> changes;
  late CheckPhoneVerifiedUseCase check;

  setUp(() {
    users = _MockUsers();
    changes = StreamController<CurrentUserState>.broadcast();
    when(() => users.changes).thenAnswer((_) => changes.stream);
    check = CheckPhoneVerifiedUseCase(users);
  });

  tearDown(() => changes.close());

  void hold(User? user, {StateStatus status = const StateStatus.success()}) =>
      when(() => users.state).thenReturn(
        CurrentUserState(user: user, status: status),
      );

  test('a verified phone passes', () async {
    hold(_user(verified: true));

    expect(
      await check(const NoParams()),
      const Right<Failure, PhoneVerificationCheck>(
        PhoneVerificationCheck.verified,
      ),
    );
  });

  test('an unverified phone needs the flow', () async {
    hold(_user(verified: false));

    expect(
      await check(const NoParams()),
      const Right<Failure, PhoneVerificationCheck>(
        PhoneVerificationCheck.flowRequired,
      ),
    );
  });

  test('a guest is signed out', () async {
    hold(null);

    expect(
      await check(const NoParams()),
      const Right<Failure, PhoneVerificationCheck>(
        PhoneVerificationCheck.signedOut,
      ),
    );
  });

  test('waits for the running load, then reads its user', () async {
    hold(null, status: const StateStatus.loading());
    final result = check(const NoParams());

    hold(_user(verified: true));
    changes.add(
      CurrentUserState(
        user: _user(verified: true),
        status: const StateStatus.success(),
      ),
    );

    expect(
      await result,
      const Right<Failure, PhoneVerificationCheck>(
        PhoneVerificationCheck.verified,
      ),
    );
  });

  testWidgets('uses the held user after the timeout', (tester) async {
    hold(_user(verified: false), status: const StateStatus.loading());
    PhoneVerificationCheck? answer;
    unawaited(
      check(const NoParams()).then(
        (value) => answer = value.toOption().toNullable(),
      ),
    );

    await tester.pump(phoneCheckTimeout + const Duration(seconds: 1));

    expect(answer, PhoneVerificationCheck.flowRequired);
  });
}

User _user({required bool verified}) => User(
  id: 'user-1',
  email: '',
  status: UserStatus.active,
  isVerified: verified,
  createdAt: DateTime.utc(2026),
);
