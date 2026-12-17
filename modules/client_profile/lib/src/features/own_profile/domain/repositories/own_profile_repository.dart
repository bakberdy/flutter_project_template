import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:core/core.dart';

/// Reads the signed-in user's own profile (`users_get_own_profile`).
abstract interface class OwnProfileRepository {
  FutureEither<OwnProfile> getOwnProfile();
}
