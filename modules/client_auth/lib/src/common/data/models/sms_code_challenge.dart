import 'package:equatable/equatable.dart';

/// A code the server sent by SMS.
class SmsCodeChallenge extends Equatable {
  const SmsCodeChallenge({
    required this.otpRequestId,
    required this.codeLength,
    required this.expiresAt,
    required this.resendAvailableAt,
  });

  /// Names the request when the code is checked.
  final String otpRequestId;
  final int codeLength;
  final DateTime expiresAt;
  final DateTime resendAvailableAt;

  @override
  List<Object?> get props => [
    otpRequestId,
    codeLength,
    expiresAt,
    resendAvailableAt,
  ];
}
