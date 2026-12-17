import 'package:core/core.dart';

/// `RATE_LIMITED`: too many registration attempts; retry at [retryAt].
final class RegistrationRateLimitedFailure extends Failure {
  const RegistrationRateLimitedFailure({
    required this.retryAt,
    required super.source,
    super.details,
  });

  /// Null when the backend did not say.
  final DateTime? retryAt;

  @override
  List<Object?> get props => [...super.props, retryAt];
}
