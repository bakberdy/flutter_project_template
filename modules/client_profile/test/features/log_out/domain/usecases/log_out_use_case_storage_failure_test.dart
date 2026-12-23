import 'package:client_profile/src/features/log_out/domain/usecases/log_out_use_case.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The log-out with the real repository, on a device whose secure storage
/// fails.
void main() {
  User? userOf(Either<Failure, User?> result) =>
      result.fold((failure) => fail('$failure'), (user) => user);

  Future<User?> signedInUser() async => userOf(
    await sl<LoadCurrentUserUseCase>().connect(const NoParams()).first,
  );

  Future<User?> savedUser() async =>
      userOf(await sl<LoadSavedUserUseCase>()(const NoParams()));

  test('ends with a guest and no saved user', () async {
    final env = await ClientFakeEnvironment.create(
      viewer: const ClientViewer.signedIn(),
    );
    addTearDown(env.dispose);
    expect(await signedInUser(), isNotNull);
    await pumpEventQueue();
    expect(await savedUser(), isNotNull);
    env.secureStorage.broken = true;

    final result = await sl<LogOutUseCase>()((beforeSignOut: null));

    expect(result.isRight(), isTrue);
    expect(await savedUser(), isNull);
    expect(await signedInUser(), isNull);
  });
}
