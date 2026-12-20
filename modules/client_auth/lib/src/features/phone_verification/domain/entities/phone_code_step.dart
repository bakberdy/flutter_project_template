import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:equatable/equatable.dart';

/// The code step after a new code was asked for: the code to enter, and the
/// end of the flow when the phone turned out to be verified already.
class PhoneCodeStep extends Equatable {
  const PhoneCodeStep({required this.request, this.outcome});

  /// The new code, or the one shown when none was sent.
  final SmsCodeRequest request;

  /// Set when the flow ends instead.
  final PhoneVerificationOutcome? outcome;

  @override
  List<Object?> get props => [request, outcome];
}
