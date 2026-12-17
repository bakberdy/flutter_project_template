import 'package:client_auth/src/features/auth/domain/entities/linked_account.dart';
import 'package:equatable/equatable.dart';

/// What a verified phone code led to (contract
/// `AuthPhoneVerificationResponse`, BRQ-01 R6, A12).
sealed class PhoneVerificationOutcome extends Equatable {
  const PhoneVerificationOutcome();
}

/// The number was free and is now the account's verified phone.
final class PhoneVerified extends PhoneVerificationOutcome {
  const PhoneVerified();

  @override
  List<Object?> get props => const [];
}

/// The account's phone was verified already (`PHONE_ALREADY_VERIFIED`):
/// the flow ends as verified, with nothing to confirm.
final class PhoneAlreadyVerified extends PhoneVerificationOutcome {
  const PhoneAlreadyVerified();

  @override
  List<Object?> get props => const [];
}

/// The number belongs to [existingAccount]: nothing changes until the
/// person confirms the link with [linkToken] (BRQ-01 A12, AC8).
final class PhoneLinkRequired extends PhoneVerificationOutcome {
  const PhoneLinkRequired({
    required this.linkToken,
    required this.linkExpiresAt,
    required this.existingAccount,
  });

  /// Single use, valid 10 minutes; never logged or persisted.
  final String linkToken;

  final DateTime linkExpiresAt;

  final LinkedAccount existingAccount;

  @override
  List<Object?> get props => [linkToken, linkExpiresAt, existingAccount];
}
