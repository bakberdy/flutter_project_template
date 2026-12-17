import 'package:equatable/equatable.dart';
import 'package:shared/src/features/auth/domain/entities/user_status.dart';

/// Why and until when an account is restricted (contract
/// `AuthAccountRestriction`, BRQ-01 A19): what the full-screen restricted
/// state shows.
class AccountRestriction extends Equatable {
  const AccountRestriction({
    required this.status,
    this.reason,
    this.blockedUntil,
    this.appealCaseId,
  }) : assert(
         status == UserStatus.suspended || status == UserStatus.banned,
         'A restriction is a suspension or a ban',
       );

  /// [UserStatus.suspended] or [UserStatus.banned].
  final UserStatus status;

  /// The localized reason the backend returned; null when the details are
  /// not known (the state then shows a generic reason).
  final String? reason;

  /// End of a suspension; null for a ban or when not known.
  final DateTime? blockedUntil;

  /// The moderation decision the user can appeal; null hides the appeal.
  final String? appealCaseId;

  @override
  List<Object?> get props => [status, reason, blockedUntil, appealCaseId];
}
