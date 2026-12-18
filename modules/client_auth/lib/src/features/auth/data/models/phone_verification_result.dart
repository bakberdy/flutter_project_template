import 'package:client_auth/src/features/auth/data/models/linked_account_model.dart';
import 'package:equatable/equatable.dart';

/// The answer of checking the code of a phone verification.
sealed class PhoneVerificationResult extends Equatable {
  const PhoneVerificationResult();
}

final class PhoneVerifiedResult extends PhoneVerificationResult {
  const PhoneVerifiedResult();

  @override
  List<Object?> get props => const [];
}

/// The number belongs to another account; [linkToken] confirms the link.
final class PhoneLinkRequiredResult extends PhoneVerificationResult {
  const PhoneLinkRequiredResult({
    required this.linkToken,
    required this.linkExpiresAt,
    required this.existingAccount,
  });

  final String linkToken;
  final DateTime linkExpiresAt;
  final LinkedAccountModel existingAccount;

  @override
  List<Object?> get props => [linkToken, linkExpiresAt, existingAccount];
}
