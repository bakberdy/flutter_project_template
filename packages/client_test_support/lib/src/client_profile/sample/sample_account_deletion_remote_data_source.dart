// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/data/models/deletion_preview_model/deletion_preview_model.dart';
import 'package:client_profile/src/features/delete_account/data/models/deletion_requested_model/deletion_requested_model.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/client_profile/sample/sample_avatar_files.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:clock/clock.dart';
import 'package:shared/shared.dart';

/// Plays a deletion: erasure is due after [erasureDays]. Requesting it ends
/// every session of the sample account, removes its picture from the device
/// and marks the account as pending deletion.
class SampleAccountDeletionRemoteDataSource
    implements AccountDeletionRemoteDataSource {
  SampleAccountDeletionRemoteDataSource(
    this._account,
    this._avatarFiles,
    this._behavior,
  );

  /// The operations the switches of [SampleCalls] name.
  static const previewOp = 'account_deletion.preview';
  static const requestOp = 'account_deletion.request';

  /// Days from the request to the erasure.
  static const erasureDays = 14;

  final SampleAccountState _account;
  final SampleAvatarFiles _avatarFiles;
  final SampleCalls _behavior;

  @override
  Future<DeletionPreviewModel> preview() async {
    await _behavior.enter(previewOp);
    return const DeletionPreviewModel(erasureDays: erasureDays);
  }

  @override
  Future<DeletionRequestedModel> request(DeletionReason reason) async {
    await _behavior.enter(requestOp);
    final dueOn = clock.now().add(const Duration(days: erasureDays));
    await _avatarFiles.delete();
    _account
      ..avatarUrl = null
      ..sessions = []
      ..exportRequest = null
      ..status = UserStatus.deletionRequested
      ..deletionDueOn = dueOn;
    return DeletionRequestedModel(dueOn: dueOn);
  }
}
