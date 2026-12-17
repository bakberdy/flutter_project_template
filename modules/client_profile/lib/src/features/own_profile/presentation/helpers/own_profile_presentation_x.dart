import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_presentation.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reputation.dart';
import 'package:shared/shared.dart';

extension OwnReputationPresentationX on OwnReputation {
  /// The reputation row of `ProfileStats` (BRQ-02 S2, R3, AC3).
  ProfileReputation toPresentation(ClientProfileLocalizations l10n) =>
      profileReputation(
        l10n,
        attendanceRatePercent: attendanceRatePercent,
        cancellations90d: cancellations90d,
        forceMajeureCancellations90d: forceMajeureCancellations90d,
        rateLabel: l10n.ownProfileRateLabel,
      );
}

extension OwnProfilePresentationX on OwnProfile {
  /// City and time on the platform, under the name.
  String metaText(ClientProfileLocalizations l10n) => profileMetaText(
    l10n,
    city: city,
    monthsOnPlatform: monthsOnPlatform,
  );
}

/// Segments of the reliability meter for a whole percent.
int ownReliabilityMeterValue(int percent) => meterSegments(percent);
