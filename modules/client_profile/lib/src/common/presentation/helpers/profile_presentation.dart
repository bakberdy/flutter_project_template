import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:shared/shared.dart';

/// The attendance meter has 10 segments (`AttendanceMeter`). A segment
/// fills only when its whole tenth is reached (floor), so 95 % never reads
/// as full.
int meterSegments(int percent) => percent.clamp(0, 100) ~/ 10;

/// A percent from the server, kept in 0..100 for display.
int displayPercent(int percent) => percent.clamp(0, 100);

/// The reputation row of `ProfileStats` (BRQ-02 S2, R3, AC3), shared by
/// the own and the public profile: a dash and the note below 3 recorded
/// events, otherwise a whole percent; the cancellations and the force majeure
/// ones are told apart. [rateLabel] differs between the two views.
ProfileReputation profileReputation(
  ClientProfileLocalizations l10n, {
  required int? attendanceRatePercent,
  required int cancellations90d,
  required int forceMajeureCancellations90d,
  required String rateLabel,
}) {
  final rate = attendanceRatePercent;
  return ProfileReputation(
    rate: rate == null ? RateState.pending : RateState.shown,
    rateValue: rate == null
        ? null
        : l10n.ownProfilePercent(displayPercent(rate)),
    rateMeterValue: rate == null ? null : meterSegments(rate),
    rateLabel: rateLabel,
    rateNote: rate == null ? l10n.ownProfileRateNote : null,
    cancellations: '$cancellations90d',
    cancellationsLabel: l10n.ownProfileCancellationsLabel,
    cancellationsNote: l10n.ownProfileForceMajeureNote(
      forceMajeureCancellations90d,
    ),
  );
}

/// City and time on the platform, under the name.
String profileMetaText(
  ClientProfileLocalizations l10n, {
  required String city,
  required int monthsOnPlatform,
}) => l10n.ownProfileMeta(
  city,
  l10n.ownProfileMonthsOnPlatform(monthsOnPlatform < 0 ? 0 : monthsOnPlatform),
);

extension LanguageCodePresentationX on String {
  /// The name of a spoken-language code.
  String languageName(ClientProfileLocalizations l10n) => switch (this) {
    'ru' => l10n.ownProfileLanguageRu,
    'kk' => l10n.ownProfileLanguageKk,
    'en' => l10n.ownProfileLanguageEn,
    _ => l10n.ownProfileLanguageOther,
  };
}
