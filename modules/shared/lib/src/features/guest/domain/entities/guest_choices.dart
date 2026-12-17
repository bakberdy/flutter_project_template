import 'package:equatable/equatable.dart';

/// What a guest chose in the optional onboarding (BRQ-01 S1 steps 1–2, R2):
/// a city and interests, kept only on the device. No server-side guest
/// profile exists.
class GuestChoices extends Equatable {
  const GuestChoices({this.cityId, this.interestIds = const []});

  /// The chosen city; null keeps the default city (Almaty).
  final String? cityId;

  /// The chosen interests (catalog ids); they rank the feed (S1 step 3) and
  /// are preselected when the guest registers (S2 step 3, AC11).
  final List<String> interestIds;

  bool get isEmpty => cityId == null && interestIds.isEmpty;

  @override
  List<Object?> get props => [cityId, interestIds];
}
