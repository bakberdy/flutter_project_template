import 'package:equatable/equatable.dart';

/// The signed-in user's own profile: the display name, the avatar and the
/// phone number.
class OwnProfile extends Equatable {
  const OwnProfile({
    required this.displayName,
    this.avatarUrl,
    this.phoneNumber,
  });

  final String displayName;

  /// Absolute address of the avatar, or a `file:` address of one on this
  /// device; null when there is none.
  final String? avatarUrl;

  /// The phone number of the account; null when it has none.
  final String? phoneNumber;

  @override
  List<Object?> get props => [displayName, avatarUrl, phoneNumber];
}
