import 'package:equatable/equatable.dart';

/// The part of the own profile the editor changes: the display name.
class EditableProfile extends Equatable {
  const EditableProfile({required this.displayName});

  final String displayName;

  EditableProfile copyWith({String? displayName}) =>
      EditableProfile(displayName: displayName ?? this.displayName);

  @override
  List<Object?> get props => [displayName];
}
