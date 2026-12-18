import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Answers with the sample account: a name, a phone number and the picture
/// kept on this device.
@Singleton(as: OwnProfileRemoteDataSource)
class SampleOwnProfileRemoteDataSource
    implements OwnProfileRemoteDataSource, SampleDataSource {
  SampleOwnProfileRemoteDataSource(this._account, this._behavior);

  /// The operation the switches of [SampleBehavior] name.
  static const getOp = 'own_profile.get';

  final SampleAccountState _account;
  final SampleBehavior _behavior;

  @override
  Future<ProfileRecord> getOwnProfile() async {
    await _behavior.enter(getOp);
    return _account.profile;
  }
}
