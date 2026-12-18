import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/common/data/sample/sample_errors.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Keeps the name of the sample account in memory. It refuses the name
/// "Admin", so the screen can show a name the rules do not allow.
@Singleton(as: ProfileEditorRemoteDataSource)
class SampleProfileEditorRemoteDataSource
    implements ProfileEditorRemoteDataSource, SampleDataSource {
  SampleProfileEditorRemoteDataSource(this._account, this._behavior);

  /// The operations the switches of [SampleBehavior] name.
  static const getOp = 'profile_editor.get';
  static const updateOp = 'profile_editor.update';

  final SampleAccountState _account;
  final SampleBehavior _behavior;

  @override
  Future<ProfileRecord> getOwnProfile() async {
    await _behavior.enter(getOp);
    return _account.profile;
  }

  @override
  Future<ProfileRecord> updateDisplayName(String displayName) async {
    await _behavior.enter(updateOp);
    if (displayName.toLowerCase() == 'admin') {
      throw sampleServerError(
        statusCode: 422,
        errorCode: 'DISPLAY_NAME_NOT_ALLOWED',
      );
    }
    _account.displayName = displayName;
    return _account.profile;
  }
}
