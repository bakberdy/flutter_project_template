import 'package:client_profile/src/features/own_profile/domain/entities/own_profile_image.dart';
import 'package:equatable/equatable.dart';

/// The signed-in user's own profile: the display name and the avatar.
class OwnProfile extends Equatable {
  const OwnProfile({required this.displayName, this.avatar});

  final String displayName;
  final OwnProfileImage? avatar;

  @override
  List<Object?> get props => [displayName, avatar];
}
