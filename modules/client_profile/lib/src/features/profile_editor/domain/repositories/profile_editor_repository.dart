import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:core/core.dart';

/// Reads and changes the editable parts of the own profile.
abstract interface class ProfileEditorRepository {
  FutureEither<EditableProfile> load();

  /// Saves [profile]; returns the profile as it was stored.
  FutureEither<EditableProfile> save(EditableProfile profile);
}
