import 'package:client_auth/src/features/phone_verification/domain/entities/phone_verification_check.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// How long [CheckPhoneVerifiedUseCase] waits for a running load of the user.
const phoneCheckTimeout = Duration(seconds: 5);

/// Whether the signed-in account has a verified phone: the first step of an
/// action that needs one (accounts that signed in with Apple or Google verify
/// a phone first).
///
/// A signed-in user is not taken for a guest while the first load runs: the
/// check waits for the load to end, and uses the held user after
/// [phoneCheckTimeout].
@lazySingleton
class CheckPhoneVerifiedUseCase
    extends UseCase<PhoneVerificationCheck, NoParams> {
  const CheckPhoneVerifiedUseCase(this._users);

  final UserRepository _users;

  @override
  FutureEither<PhoneVerificationCheck> call(NoParams params) async {
    final user = await _settledUser();
    if (user == null) return const Right(PhoneVerificationCheck.signedOut);
    return Right(
      user.isVerified
          ? PhoneVerificationCheck.verified
          : PhoneVerificationCheck.flowRequired,
    );
  }

  Future<User?> _settledUser() async {
    if (_users.state.isSettled) return _users.state.user;
    final settled = _users.changes.firstWhere(
      (state) => state.isSettled,
      // The repository was disposed before a load ended.
      orElse: () => _users.state,
    );
    final state = await settled.timeout(
      phoneCheckTimeout,
      onTimeout: () => _users.state,
    );
    return state.user;
  }
}
