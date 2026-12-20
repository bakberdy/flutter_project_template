// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/client_profile/sample/sample_avatar_files.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:core/core.dart';

/// Keeps the picture as a file on this device and reports progress in four
/// steps, spread over the delay of [SampleCalls].
class SampleProfilePhotosRemoteDataSource
    implements ProfilePhotosRemoteDataSource {
  SampleProfilePhotosRemoteDataSource(
    this._account,
    this._files,
    this._behavior,
  );

  /// The operations the switches of [SampleCalls] name.
  static const uploadOp = 'profile_photos.upload';
  static const removeOp = 'profile_photos.remove';

  static const _steps = 4;

  final SampleAccountState _account;
  final SampleAvatarFiles _files;
  final SampleCalls _behavior;

  @override
  Future<void> uploadAvatar({
    required AppPickedFile file,
    required void Function(double progress) onProgress,
  }) async {
    await _behavior.enter(uploadOp);
    final step = _behavior.delay ~/ _steps;
    for (var sent = 1; sent <= _steps; sent++) {
      if (step > Duration.zero) await Future<void>.delayed(step);
      onProgress(sent / _steps);
    }
    _account.avatarUrl = await _files.write(file.bytes);
  }

  @override
  Future<void> removeAvatar() async {
    await _behavior.enter(removeOp);
    await _files.delete();
    _account.avatarUrl = null;
  }
}
