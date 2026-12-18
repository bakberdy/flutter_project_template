import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_avatar_files.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/data/models/deletion_preview_record.dart';
import 'package:client_profile/src/features/delete_account/data/models/deletion_record.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Plays a deletion: erasure is due after [erasureDays]. Requesting it ends
/// every session of the sample account, removes its picture from the device
/// and marks the account as pending deletion.
@Singleton(as: AccountDeletionRemoteDataSource)
class SampleAccountDeletionRemoteDataSource
    implements AccountDeletionRemoteDataSource, SampleDataSource {
  SampleAccountDeletionRemoteDataSource(
    this._account,
    this._avatarFiles,
    this._behavior,
  );

  /// The operations the switches of [SampleBehavior] name.
  static const previewOp = 'account_deletion.preview';
  static const requestOp = 'account_deletion.request';

  /// Days from the request to the erasure.
  static const erasureDays = 14;

  final SampleAccountState _account;
  final SampleAvatarFiles _avatarFiles;
  final SampleBehavior _behavior;

  @override
  Future<DeletionPreviewRecord> preview() async {
    await _behavior.enter(previewOp);
    return const DeletionPreviewRecord(erasureDays: erasureDays);
  }

  @override
  Future<DeletionRecord> request(DeletionReason reason) async {
    await _behavior.enter(requestOp);
    final dueOn = DateTime.now().add(const Duration(days: erasureDays));
    await _avatarFiles.delete();
    _account
      ..avatarUrl = null
      ..sessions = []
      ..exportRequest = null
      ..status = UserStatus.deletionRequested
      ..deletionDueOn = dueOn;
    return DeletionRecord(dueOn: dueOn);
  }
}
