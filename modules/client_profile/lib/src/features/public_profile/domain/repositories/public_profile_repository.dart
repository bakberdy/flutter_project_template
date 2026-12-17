import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:core/core.dart';

/// Reads another person's public profile (`users_get_public_profile`).
abstract interface class PublicProfileRepository {
  FutureEither<PublicProfile> getPublicProfile(String userId);
}
