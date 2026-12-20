// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';

/// Answers with the sample account: a name, a phone number and the picture
/// kept on this device.
class SampleOwnProfileRemoteDataSource implements OwnProfileRemoteDataSource {
  SampleOwnProfileRemoteDataSource(this._account, this._behavior);

  /// The operation the switches of [SampleCalls] name.
  static const getOp = 'own_profile.get';

  final SampleAccountState _account;
  final SampleCalls _behavior;

  @override
  Future<ProfileRecord> getOwnProfile() async {
    await _behavior.enter(getOp);
    return _account.profile;
  }
}
