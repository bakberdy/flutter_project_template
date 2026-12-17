import 'package:client_profile/src/features/public_profile/domain/entities/public_profile_image.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_reputation.dart';
import 'package:equatable/equatable.dart';

/// Another person's public profile (BRQ-02 S1, S2, R1, AC1). By design it
/// has no field for reliability, gender, phone, date of birth, age or exact
/// location: they never reach the client.
class PublicProfile extends Equatable {
  const PublicProfile({
    required this.userId,
    required this.displayName,
    required this.interests,
    required this.languages,
    required this.city,
    required this.monthsOnPlatform,
    required this.isCommercial,
    required this.eventsCreated,
    required this.eventsAttended,
    this.avatar,
    this.cover,
    this.reputation,
  });

  final String userId;
  final String displayName;
  final PublicProfileImage? avatar;

  /// Null shows the default mountain cover.
  final PublicProfileImage? cover;

  /// Localized names.
  final List<String> interests;

  /// Codes: `ru`, `kk`, `en`, `other`.
  final List<String> languages;

  /// Localized name.
  final String city;
  final int monthsOnPlatform;
  final bool isCommercial;
  final int eventsCreated;
  final int eventsAttended;

  /// Null when the person holds no recorded event: no reputation row.
  final PublicReputation? reputation;

  @override
  List<Object?> get props => [
    userId,
    displayName,
    avatar,
    cover,
    interests,
    languages,
    city,
    monthsOnPlatform,
    isCommercial,
    eventsCreated,
    eventsAttended,
    reputation,
  ];
}
