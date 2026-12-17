import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile_image.dart';

/// What the live backend returns for a new user: no avatar.
Map<String, Object?> newUserJson() => {
  'user_id': 'u-1',
  'display_name': 'Aida Nur',
  'avatar': null,
};

OwnProfile profile({OwnProfileImage? avatar}) =>
    OwnProfile(displayName: 'Aida Nur', avatar: avatar);
