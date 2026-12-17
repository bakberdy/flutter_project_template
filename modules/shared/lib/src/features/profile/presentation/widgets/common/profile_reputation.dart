import 'package:flutter/foundation.dart';

/// Figma `Rate` of `Product/Shared/ProfileStats`.
enum RateState {
  /// The attendance rate and its meter.
  shown,

  /// Fewer than 3 recorded events (BRQ-02 R3, S2.2): «—» and a note.
  pending,
}

/// The second row of `Product/Shared/ProfileStats`: attendance rate on the
/// person's events and cancellations in the last 90 days. Shown only when
/// the person has at least one recorded event they held (BRQ-02 S1.2).
@immutable
class ProfileReputation {
  const ProfileReputation({
    required this.rate,
    required this.rateLabel,
    required this.cancellations,
    required this.cancellationsLabel,
    this.rateValue,
    this.rateMeterValue,
    this.rateNote,
    this.cancellationsNote,
  }) : assert(
         rate == RateState.pending || rateValue != null,
         'A shown rate needs its value',
       );

  final RateState rate;

  /// Figma `Rate Value`, for example «80 %»; ignored while [rate] is
  /// pending, which always shows «—».
  final String? rateValue;

  /// Filled meter segments, 0–10 (`round(rate / 10)`); null hides the
  /// meter. Only drawn while [rate] is shown.
  final int? rateMeterValue;

  /// Figma `Rate Label`, for example «явка на встречах человека».
  final String rateLabel;

  /// The pending note, for example «покажем после 3 встреч с отметкой
  /// явки»; also shown under a shown rate when given.
  final String? rateNote;

  /// Figma `Cancellations`.
  final String cancellations;

  /// Figma `Cancellations Label`, for example «отмена за 90 дней».
  final String cancellationsLabel;

  /// Figma `Cancellations Note` (force majeure, BRQ-02 S2.1); null is
  /// `Show Cancellations Note=false`.
  final String? cancellationsNote;

  @override
  bool operator ==(Object other) =>
      other is ProfileReputation &&
      other.rate == rate &&
      other.rateValue == rateValue &&
      other.rateMeterValue == rateMeterValue &&
      other.rateLabel == rateLabel &&
      other.rateNote == rateNote &&
      other.cancellations == cancellations &&
      other.cancellationsLabel == cancellationsLabel &&
      other.cancellationsNote == cancellationsNote;

  @override
  int get hashCode => Object.hash(
    rate,
    rateValue,
    rateMeterValue,
    rateLabel,
    rateNote,
    cancellations,
    cancellationsLabel,
    cancellationsNote,
  );
}
