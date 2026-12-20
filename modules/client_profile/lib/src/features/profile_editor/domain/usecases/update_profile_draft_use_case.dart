import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/profile_draft.dart';
import 'package:injectable/injectable.dart';

/// The draft after the name on screen changed, compared with the saved
/// profile.
@lazySingleton
class UpdateProfileDraftUseCase {
  const UpdateProfileDraftUseCase();

  ProfileDraft call({
    required EditableProfile saved,
    required EditableProfile draft,
    required String name,
  }) {
    final value = draft.copyWith(displayName: name);
    // The saved profile is the data model, so compare the name, not the type.
    return ProfileDraft(
      value: value,
      dirty: value.displayName != saved.displayName,
    );
  }
}
