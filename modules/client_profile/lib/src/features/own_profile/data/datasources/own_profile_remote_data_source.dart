import 'package:client_profile/src/features/own_profile/data/models/own_profile_model/own_profile_model.dart';

/// Reads the own profile of the signed-in account.
abstract interface class OwnProfileRemoteDataSource {
  /// The name, the picture and the way the account signs in. The address of
  /// the picture is absolute and `https` (`http` only to a local server, in a
  /// development build); the app shows no picture for any other. Needs a
  /// signed-in session. Throws an `ApiException` when the request fails, with
  /// status 401 when the session is gone.
  Future<OwnProfileModel> getOwnProfile();
}
