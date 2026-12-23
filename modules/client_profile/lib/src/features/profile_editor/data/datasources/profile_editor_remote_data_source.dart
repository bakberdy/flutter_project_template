import 'package:client_profile/src/features/profile_editor/data/models/editable_profile_model/editable_profile_model.dart';

/// Reads and changes the editable part of the own profile.
///
/// Both operations need a signed-in session and throw an `ApiException` when
/// the request fails.
abstract interface class ProfileEditorRemoteDataSource {
  /// The own profile as it is now.
  Future<EditableProfileModel> getOwnProfile();

  /// Saves [displayName], already trimmed, and returns the profile as saved.
  /// Throws a bad response with the error code `INVALID_DISPLAY_NAME` when the
  /// name breaks the length rule and `DISPLAY_NAME_NOT_ALLOWED` when the
  /// service refuses the name itself. With any other code, a field error of
  /// `display_name` shows its message under the field.
  Future<EditableProfileModel> updateDisplayName(String displayName);
}
