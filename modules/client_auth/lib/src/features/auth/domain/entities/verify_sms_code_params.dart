import 'package:equatable/equatable.dart';

/// The code the user entered for a sent [otpRequestId].
class VerifySmsCodeParams extends Equatable {
  const VerifySmsCodeParams({required this.otpRequestId, required this.code});

  final String otpRequestId;
  final String code;

  @override
  List<Object?> get props => [otpRequestId, code];
}
