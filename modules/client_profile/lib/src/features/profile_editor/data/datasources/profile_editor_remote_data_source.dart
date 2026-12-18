import 'package:client_profile/src/common/data/models/profile_record.dart';

/// Reads and changes the editable part of the own profile.
///
/// Both operations need a signed-in session and throw an `ApiException` when
/// the request fails.
abstract interface class ProfileEditorRemoteDataSource {
  /// The own profile as it is now.
  Future<ProfileRecord> getOwnProfile();

  /// Saves [displayName], already trimmed, and returns the profile as saved.
  /// Throws a bad response with the error code `INVALID_DISPLAY_NAME` when the
  /// name breaks the length rule and `DISPLAY_NAME_NOT_ALLOWED` when the
  /// service refuses the name itself.
  Future<ProfileRecord> updateDisplayName(String displayName);
}
