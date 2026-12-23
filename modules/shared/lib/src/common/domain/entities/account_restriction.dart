import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:shared/src/common/domain/entities/user_status.dart';

/// Why and until when an account is restricted: what the full-screen
/// restricted state shows.
class AccountRestriction extends Equatable {
  const AccountRestriction({
    required this.status,
    this.reason,
    this.blockedUntil,
  }) : assert(
         status == UserStatus.suspended || status == UserStatus.banned,
         'A restriction is a suspension or a ban',
       );

  /// The restriction the API layer reported.
  factory AccountRestriction.reported(AccountRestrictionReport report) =>
      AccountRestriction(
        status: report.banned ? UserStatus.banned : UserStatus.suspended,
        reason: report.statusReason,
        blockedUntil: report.blockedUntil,
      );

  /// [UserStatus.suspended] or [UserStatus.banned].
  final UserStatus status;

  /// The localized reason the backend returned; null when the details are
  /// not known (the state then shows a generic reason).
  final String? reason;

  /// End of a suspension; null for a ban or when not known.
  final DateTime? blockedUntil;

  /// A ban, not a suspension.
  bool get isBan => status == UserStatus.banned;

  /// The end of a suspension worth showing at [now]: null for a ban, when
  /// the end is not known, or when it has passed (a date in the past says
  /// nothing).
  DateTime? endShownAt(DateTime now) {
    final until = blockedUntil;
    if (isBan || until == null || until.isBefore(now)) return null;
    return until;
  }

  @override
  List<Object?> get props => [status, reason, blockedUntil];
}
