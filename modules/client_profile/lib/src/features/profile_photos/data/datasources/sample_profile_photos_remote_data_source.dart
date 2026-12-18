import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_avatar_files.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Keeps the picture as a file on this device and reports progress in four
/// steps, spread over the delay of [SampleBehavior].
@Singleton(as: ProfilePhotosRemoteDataSource)
class SampleProfilePhotosRemoteDataSource
    implements ProfilePhotosRemoteDataSource, SampleDataSource {
  SampleProfilePhotosRemoteDataSource(
    this._account,
    this._files,
    this._behavior,
  );

  /// The operations the switches of [SampleBehavior] name.
  static const uploadOp = 'profile_photos.upload';
  static const removeOp = 'profile_photos.remove';

  static const _steps = 4;

  final SampleAccountState _account;
  final SampleAvatarFiles _files;
  final SampleBehavior _behavior;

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
