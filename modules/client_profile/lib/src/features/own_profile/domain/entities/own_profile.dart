import 'package:client_profile/src/features/own_profile/domain/entities/own_profile_image.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reputation.dart';
import 'package:equatable/equatable.dart';

/// The signed-in user's own profile (BRQ-02 S1, S2, S3, S7, AC1, AC3).
/// Owner-only
/// values that no screen shows yet (gender, who set the Commercial label)
/// are not read.
class OwnProfile extends Equatable {
  const OwnProfile({
    required this.displayName,
    required this.interests,
    required this.languages,
    required this.city,
    required this.monthsOnPlatform,
    required this.isCommercial,
    required this.eventsCreated,
    required this.eventsAttended,
    required this.reliability,
    this.isCommercialSetByModerator = false,
    this.avatar,
    this.cover,
    this.reputation,
  });

  final String displayName;
  final OwnProfileImage? avatar;

  /// Null shows the default mountain cover.
  final OwnProfileImage? cover;

  /// Localized names.
  final List<String> interests;

  /// Codes: `ru`, `kk`, `en`, `other`.
  final List<String> languages;

  /// Localized name.
  final String city;
  final int monthsOnPlatform;
  final bool isCommercial;

  /// A moderator set the Commercial label: the owner cannot turn it off
  /// (BRQ-02 S7, Decision Q-USERS-3).
  final bool isCommercialSetByModerator;
  final int eventsCreated;
  final int eventsAttended;

  /// Null when the person holds no recorded event: no reputation row.
  final OwnReputation? reputation;

  final OwnReliability reliability;

  @override
  List<Object?> get props => [
    displayName,
    avatar,
    cover,
    interests,
    languages,
    city,
    monthsOnPlatform,
    isCommercial,
    isCommercialSetByModerator,
    eventsCreated,
    eventsAttended,
    reputation,
    reliability,
  ];
}
