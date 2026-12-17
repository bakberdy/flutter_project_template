import 'package:client_profile/src/features/own_profile/domain/entities/own_appeal_status.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile_image.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability_restriction.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reputation.dart';

/// What the live backend returns today: zeros and nulls.
Map<String, Object?> newUserJson() => {
  'user_id': 'u-1',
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
  'commercial': {'is_commercial': false, 'set_by': null},
  'gender': 'female',
  'stats': {'events_created': 0, 'events_attended': 0, 'reputation': null},
  'reliability': {
    'percent': null,
    'confirmations_counted': 0,
    'restriction': null,
  },
};

OwnProfile profile({
  bool isCommercial = false,
  OwnProfileImage? avatar,
  OwnProfileImage? cover,
  OwnReputation? reputation,
  OwnReliability reliability = const OwnReliability(confirmationsCounted: 0),
  int months = 0,
}) => OwnProfile(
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
  reliability: reliability,
);

OwnReliability restricted({OwnAppealStatus? appeal}) => OwnReliability(
  percent: 40,
  confirmationsCounted: 6,
  restriction: OwnReliabilityRestriction(
    since: DateTime.utc(2026, 11, 3, 12),
    reason: 'Attendance 40 % is below 60 %.',
    decisionId: 'decision-1',
    appealStatus: appeal,
  ),
);
