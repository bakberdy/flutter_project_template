import 'package:client_profile/src/features/public_profile/data/api/public_profile_api.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile_image.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_reputation.dart';

extension UserPublicProfileResponseMapper on UserPublicProfileResponse {
  PublicProfile toEntity() => PublicProfile(
    userId: userId,
    displayName: displayName,
    avatar: avatar?.toEntity(),
    cover: cover?.toEntity(),
    interests: [for (final item in interests) item.name],
    languages: spokenLanguages,
    city: city.name,
    monthsOnPlatform: monthsOnPlatform,
    isCommercial: isCommercial,
    eventsCreated: stats.eventsCreated,
    eventsAttended: stats.eventsAttended,
    reputation: stats.reputation?.toEntity(),
  );
}

extension on MediaImage {
  PublicProfileImage toEntity() =>
      PublicProfileImage(url: url, altText: altText);
}

extension on UserReputation {
  PublicReputation toEntity() => PublicReputation(
    eventsHeld: eventsHeld,
    attendanceRatePercent: attendanceRatePercent,
    cancellations90d: cancellations90d,
    forceMajeureCancellations90d: forceMajeureCancellations90d,
  );
}
