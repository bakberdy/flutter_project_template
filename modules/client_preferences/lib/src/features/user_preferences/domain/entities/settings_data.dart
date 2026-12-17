import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_state.dart';
import 'package:equatable/equatable.dart';

/// What the Settings screen shows (BRQ-02 S4): the feed mode and the two
/// consents.
class SettingsData extends Equatable {
  const SettingsData({
    required this.feedPersonalized,
    required this.personalData,
    required this.location,
    required this.marketing,
    required this.marketingMaxPerWeek,
  });

  /// False is the non-personalized feed (FR-031).
  final bool feedPersonalized;

  /// C1, the personal data consent given at registration: it cannot be
  /// switched off here; withdrawing it means deleting the account (A7).
  final ConsentState personalData;
  final ConsentState location;
  final ConsentState marketing;

  /// The marketing frequency named in the C5 description (BRQ-10 R3).
  final int marketingMaxPerWeek;

  ConsentState consent(ConsentKind kind) => switch (kind) {
    ConsentKind.location => location,
    ConsentKind.marketing => marketing,
  };

  SettingsData copyWith({
    bool? feedPersonalized,
    ConsentState? location,
    ConsentState? marketing,
  }) => SettingsData(
    feedPersonalized: feedPersonalized ?? this.feedPersonalized,
    personalData: personalData,
    location: location ?? this.location,
    marketing: marketing ?? this.marketing,
    marketingMaxPerWeek: marketingMaxPerWeek,
  );

  @override
  List<Object?> get props => [
    feedPersonalized,
    personalData,
    location,
    marketing,
    marketingMaxPerWeek,
  ];
}
