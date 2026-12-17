import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:equatable/equatable.dart';

/// What asking for a phone-verification code led to (BRQ-01 R6).
sealed class PhoneCodeRequestOutcome extends Equatable {
  const PhoneCodeRequestOutcome();
}

/// A code was sent; [request] describes it.
final class PhoneCodeSent extends PhoneCodeRequestOutcome {
  const PhoneCodeSent(this.request);

  final SmsCodeRequest request;

  @override
  List<Object?> get props => [request];
}

/// The account's phone was verified already (`PHONE_ALREADY_VERIFIED`):
/// no code is needed and the flow ends as verified.
final class PhoneCodeAlreadyVerified extends PhoneCodeRequestOutcome {
  const PhoneCodeAlreadyVerified();

  @override
  List<Object?> get props => const [];
}
