import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// Consent C5 "Recommendations and news" (BRQ-10 S2, R3, A8) as both the
/// notification settings and Settings show it.
class MarketingConsent extends Equatable {
  const MarketingConsent({
    required this.granted,
    required this.maxPerWeek,
    this.resetForNewText = false,
  });

  final bool granted;

  /// The most marketing pushes sent in 7 days (BRQ-10 R3).
  final int maxPerWeek;

  /// The consent text changed materially and the consent was withdrawn;
  /// the user is told why the box is unticked (A8).
  final bool resetForNewText;

  @override
  List<Object?> get props => [granted, maxPerWeek, resetForNewText];
}

/// Reads and records C5 (`users_get_consents`, `users_record_consent`) for
/// modules that do not own the consents; the preferences module implements
/// it, so every place shows the same server value.
abstract interface class MarketingConsentStore {
  FutureEither<MarketingConsent> read();

  /// Records the change with the document versions in force (R6).
  FutureEither<MarketingConsent> record({required bool granted});
}
