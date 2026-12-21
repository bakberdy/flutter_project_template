import 'package:equatable/equatable.dart';

/// A sent sign-in code.
class SmsCodeRequest extends Equatable {
  const SmsCodeRequest({
    required this.otpRequestId,
    required this.codeLength,
    required this.expiresAt,
    required this.resendAvailableAt,
  });

  /// Identifies the code when it is verified.
  final String otpRequestId;

  /// Digits of the code (6).
  final int codeLength;

  /// End of the code's validity (sent + 5 minutes).
  final DateTime expiresAt;

  /// From when a new code may be requested (sent + 60 s).
  final DateTime resendAvailableAt;

  /// Whether [code] is complete and can be sent for verification.
  bool accepts(String code) => code.length == codeLength;

  @override
  List<Object?> get props => [
    otpRequestId,
    codeLength,
    expiresAt,
    resendAvailableAt,
  ];
}
