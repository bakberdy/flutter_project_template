import 'package:client_profile/src/common/data/models/account_record.dart';
import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Answers with the sample account. Its status can be switched to a
/// restricted or deleted one through [SampleAccountState].
@Singleton(as: UserProfileRemoteDataSource)
class SampleUserProfileRemoteDataSource
    implements UserProfileRemoteDataSource, SampleDataSource {
  SampleUserProfileRemoteDataSource(this._account, this._behavior);

  /// The operations the switches of [SampleBehavior] name.
  static const getCurrentUserOp = 'user_profile.get_current_user';
  static const logOutOp = 'user_profile.log_out';

  final SampleAccountState _account;
  final SampleBehavior _behavior;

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
  Future<void> logOut() => _behavior.enter(logOutOp);
}
