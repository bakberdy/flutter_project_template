import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:equatable/equatable.dart';

/// The values on screen and whether they differ from the saved profile.
class ProfileDraft extends Equatable {
  const ProfileDraft({required this.value, required this.dirty});

  final EditableProfile value;

  /// The draft differs from the saved profile: it can be saved, and leaving
  /// asks first.
  final bool dirty;

  @override
  List<Object?> get props => [value, dirty];
}
