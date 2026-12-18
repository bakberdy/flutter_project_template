import 'package:equatable/equatable.dart';

/// What the API layer learned about the state of the signed-in account and
/// reports to the app, which owns what to show for it. The app's
/// `ApiErrorInterpreter` and `SessionRefresher` create the reports.
sealed class AccountStateReport extends Equatable {
  const AccountStateReport();
}

/// A suspended or banned account.
final class AccountRestrictionReport extends AccountStateReport {
  const AccountRestrictionReport({
    required this.banned,
    this.blockedUntil,
    this.statusReason,
    this.blockedOperation = false,
  });

  /// A ban (otherwise a suspension).
  final bool banned;

  /// End of a suspension; null for a ban.
  final DateTime? blockedUntil;

  /// The localized reason the backend returned.
  final String? statusReason;

  /// The report comes from an operation that was refused, so the app
  /// should refresh the user to switch to the restricted state.
  final bool blockedOperation;

  @override
  List<Object?> get props => [
    banned,
    blockedUntil,
    statusReason,
    blockedOperation,
  ];
}

/// The account is pending deletion: the session ended and sign-in is refused
/// until [dueOn].
final class AccountDeletionPendingReport extends AccountStateReport {
  const AccountDeletionPendingReport({this.dueOn});

  /// The date the account will be deleted.
  final DateTime? dueOn;

  @override
  List<Object?> get props => [dueOn];
}
