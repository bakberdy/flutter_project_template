import 'package:client_profile/src/features/profile_editor/data/api/profile_editor_api.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';

extension EditableProfileResponseMapper on UserOwnProfileResponse {
  EditableProfile toEditable() => EditableProfile(displayName: displayName);
}

extension EditableProfileRequestMapper on EditableProfile {
  UserProfileUpdateRequest toRequest() =>
      UserProfileUpdateRequest(displayName: displayName.trim());
}
