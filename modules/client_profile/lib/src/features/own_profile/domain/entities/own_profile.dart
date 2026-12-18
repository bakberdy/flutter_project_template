import 'package:client_profile/src/common/domain/linked_provider.dart';
import 'package:equatable/equatable.dart';

/// The signed-in user's own profile: the display name, the avatar and how
/// the account signs in.
class OwnProfile extends Equatable {
  const OwnProfile({
    required this.displayName,
    this.avatarUrl,
    this.phoneNumber,
    this.linkedProvider,
  });

  final String displayName;

  /// Absolute address of the avatar, or a `file:` address of one on this
  /// device; null when there is none.
  final String? avatarUrl;

  /// The phone number the account signs in with; null when it has none.
  final String? phoneNumber;

  /// The provider the account is linked to; null when none is.
  final LinkedProvider? linkedProvider;

  @override
  List<Object?> get props => [
    displayName,
    avatarUrl,
    phoneNumber,
    linkedProvider,
  ];
}
