import 'package:client_profile/src/features/own_profile/data/api/own_profile_api.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_appeal_status.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile_image.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability_restriction.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reputation.dart';

extension UserOwnProfileResponseMapper on UserOwnProfileResponse {
  OwnProfile toEntity() => OwnProfile(
    displayName: displayName,
    avatar: avatar?.toEntity(),
    cover: cover?.toEntity(),
    interests: [for (final item in interests) item.name],
    languages: spokenLanguages,
    city: city.name,
    monthsOnPlatform: monthsOnPlatform,
    isCommercial: commercial.isCommercial,
    isCommercialSetByModerator: commercial.setBy == 'moderator',
    eventsCreated: stats.eventsCreated,
    eventsAttended: stats.eventsAttended,
    reputation: stats.reputation?.toEntity(),
    reliability: reliability.toEntity(),
  );
}

extension on MediaImage {
  OwnProfileImage toEntity() => OwnProfileImage(
    url: url,
    altText: altText,
    mediaId: mediaId,
  );
}

extension on UserReputation {
  OwnReputation toEntity() => OwnReputation(
    eventsHeld: eventsHeld,
    attendanceRatePercent: attendanceRatePercent,
    cancellations90d: cancellations90d,
    forceMajeureCancellations90d: forceMajeureCancellations90d,
  );
}

extension on UserReliability {
  OwnReliability toEntity() => OwnReliability(
    percent: percent,
    confirmationsCounted: confirmationsCounted,
    restriction: restriction?.toEntity(),
  );
}

extension on UserReliabilityRestriction {
  OwnReliabilityRestriction toEntity() => OwnReliabilityRestriction(
    since: since,
    reason: reason,
    decisionId: decisionId,
    appealStatus: switch (appealStatus) {
      null => null,
      'upheld' => OwnAppealStatus.upheld,
      'rejected' => OwnAppealStatus.rejected,
      // `under_review`, and a status this client does not know: an appeal
      // exists, so the Appeal action must not be offered again.
      _ => OwnAppealStatus.underReview,
    },
  );
}
