import 'package:core/core.dart';

/// `OTP_CODE_INVALID`: a wrong code; [attemptsLeft] more tries remain for
/// it (BRQ-01 A8, R8).
final class OtpCodeInvalidFailure extends Failure {
  const OtpCodeInvalidFailure({
    required this.attemptsLeft,
    required super.source,
    super.details,
  });

  /// Null when the backend did not say.
  final int? attemptsLeft;

  @override
  List<Object?> get props => [...super.props, attemptsLeft];
}
