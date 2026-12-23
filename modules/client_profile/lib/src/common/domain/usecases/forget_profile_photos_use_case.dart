import 'package:client_profile/src/common/domain/repositories/profile_photo_cache_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Forgets the profile photos this device holds. The app calls it when nobody
/// is signed in any more, when another user takes over and when an account
/// deletion is requested.
@lazySingleton
class ForgetProfilePhotosUseCase extends UseCase<void, NoParams> {
  ForgetProfilePhotosUseCase(this._photos);

  final ProfilePhotoCacheRepository _photos;

  @override
  FutureEither<void> call(NoParams params) => _photos.clear();
}
