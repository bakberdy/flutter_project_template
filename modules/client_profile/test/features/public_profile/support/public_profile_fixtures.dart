import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile_image.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_reputation.dart';

/// What the backend returns for a person with no events yet.
Map<String, Object?> publicJson() => {
  'user_id': 'u-2',
  'display_name': 'Aida Nur',
  'avatar': null,
  'cover': null,
  'interests': [
    {'id': 'i-1', 'name': 'Hiking'},
    {'id': 'i-2', 'name': 'Chess'},
  ],
  'spoken_languages': ['ru', 'kk'],
  'city': {'id': 'c-1', 'name': 'Almaty'},
  'months_on_platform': 0,
  'is_commercial': false,
  'stats': {'events_created': 0, 'events_attended': 0, 'reputation': null},
};

PublicProfile publicProfile({
  bool isCommercial = false,
  PublicProfileImage? avatar,
  PublicProfileImage? cover,
  PublicReputation? reputation,
  int months = 0,
}) => PublicProfile(
  userId: 'u-2',
  displayName: 'Aida Nur',
  avatar: avatar,
  cover: cover,
  interests: const ['Hiking', 'Chess'],
  languages: const ['ru', 'kk'],
  city: 'Almaty',
  monthsOnPlatform: months,
  isCommercial: isCommercial,
  eventsCreated: 0,
  eventsAttended: 0,
  reputation: reputation,
);
