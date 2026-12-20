// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';

/// Keeps the name of the sample account in memory. It refuses the name
/// "Admin", so the screen can show a name the rules do not allow.
class SampleProfileEditorRemoteDataSource
    implements ProfileEditorRemoteDataSource {
  SampleProfileEditorRemoteDataSource(this._account, this._behavior);

  /// The operations the switches of [SampleCalls] name.
  static const getOp = 'profile_editor.get';
  static const updateOp = 'profile_editor.update';

  final SampleAccountState _account;
  final SampleCalls _behavior;

  @override
  Future<ProfileRecord> getOwnProfile() async {
    await _behavior.enter(getOp);
    return _account.profile;
  }

  @override
  Future<ProfileRecord> updateDisplayName(String displayName) async {
    await _behavior.enter(updateOp);
    if (displayName.toLowerCase() == 'admin') {
      throw SampleCalls.backendError(
        statusCode: 422,
        errorCode: 'DISPLAY_NAME_NOT_ALLOWED',
      );
    }
    _account.displayName = displayName;
    return _account.profile;
  }
}
