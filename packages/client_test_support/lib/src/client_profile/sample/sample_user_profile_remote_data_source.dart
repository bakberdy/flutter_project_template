// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/common/data/models/account_record.dart';
import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:core/core.dart';

/// Answers with the sample account, the person who signed in. Its status can
/// be switched to a restricted or deleted one through [SampleAccountState].
class SampleUserProfileRemoteDataSource implements UserProfileRemoteDataSource {
  SampleUserProfileRemoteDataSource(this._account, this._behavior);

  /// The operations the switches of [SampleCalls] name.
  static const getCurrentUserOp = 'user_profile.get_current_user';
  static const logOutOp = 'user_profile.log_out';

  final SampleAccountState _account;
  final SampleCalls _behavior;

  @override
  Future<AccountRecord> getCurrentUser({ApiCancelToken? cancelToken}) async {
    await _behavior.enter(getCurrentUserOp);
    return AccountRecord(
      userId: _account.userId,
      status: _account.status,
      phoneVerified: _account.phoneVerified,
      createdAt: _account.createdAt,
      displayName: _account.displayName,
    );
  }

  @override
  Future<void> logOut() async {
    await _behavior.enter(logOutOp);
    _account.signOut();
  }
}
