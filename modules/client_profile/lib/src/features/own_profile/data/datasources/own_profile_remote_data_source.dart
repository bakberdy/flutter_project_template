import 'package:client_profile/src/common/data/models/profile_record.dart';

/// Reads the own profile of the signed-in account.
abstract interface class OwnProfileRemoteDataSource {
  /// The name, the picture and the way the account signs in. Needs a
  /// signed-in session. Throws an `ApiException` when the request fails, with
  /// status 401 when the session is gone.
  Future<ProfileRecord> getOwnProfile();
}
