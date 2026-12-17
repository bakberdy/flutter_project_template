import 'package:core/core.dart';

/// The registration is refused for age (BRQ-01 R10, A14, AC10).
sealed class RegistrationAgeFailure extends Failure {
  const RegistrationAgeFailure({required super.source, super.details});
}

/// Under [minimumAge] on the registration date (Asia/Almaty): found before
/// sending (no request), or `UNDER_MINIMUM_AGE` from the backend.
final class UnderMinimumAgeFailure extends RegistrationAgeFailure {
  const UnderMinimumAgeFailure({
    required this.minimumAge,
    required super.source,
    super.details,
  });

  final int minimumAge;

  @override
  List<Object?> get props => [...super.props, minimumAge];
}

/// `REGISTRATION_BLOCKED`: an earlier under-age attempt flagged the
/// identity until [retryAt] (`details.retry_at`, the flag end).
final class RegistrationBlockedFailure extends RegistrationAgeFailure {
  const RegistrationBlockedFailure({
    required this.retryAt,
    required super.source,
    super.details,
  });

  /// Null when the backend did not say.
  final DateTime? retryAt;

  @override
  List<Object?> get props => [...super.props, retryAt];
}
