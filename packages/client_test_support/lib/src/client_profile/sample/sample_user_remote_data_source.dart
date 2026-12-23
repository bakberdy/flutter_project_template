import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// Answers with the sample account, the person who signed in. Its status can
/// be switched to a restricted or deleted one through [SampleAccountState].
class SampleUserRemoteDataSource implements UserRemoteDataSource {
  SampleUserRemoteDataSource(this._account, this._behavior);

  /// The operations the switches of [SampleCalls] name.
  static const getCurrentUserOp = 'user_profile.get_current_user';
  static const logOutOp = 'user_profile.log_out';

  final SampleAccountState _account;
  final SampleCalls _behavior;

  @override
  Future<AccountModel> getCurrentUser({ApiCancelToken? cancelToken}) async {
    await _behavior.enter(getCurrentUserOp);
    return AccountModel(
      id: _account.userId,
      status: _account.status,
      isVerified: _account.phoneVerified,
      createdAt: _account.createdAt,
      email: _account.email,
      displayName: _account.displayName,
    );
  }

  @override
  Future<void> logOut({required String refreshToken}) async {
    await _behavior.enter(logOutOp);
    _account.signOut();
  }
}
