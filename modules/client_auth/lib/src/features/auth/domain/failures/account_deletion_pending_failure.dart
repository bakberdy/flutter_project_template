import 'package:core/core.dart';

/// `ACCOUNT_DELETION_PENDING`: the account is pending deletion, so the
/// sign-in is refused and the deletion state shows the date (BRQ-01 A19,
/// Story 101.6, D4).
final class AccountDeletionPendingFailure extends Failure {
  const AccountDeletionPendingFailure({
    required this.dueOn,
    required super.source,
    super.details,
  });

  /// The date the account will be deleted; null when the backend sent none.
  final DateTime? dueOn;

  @override
  List<Object?> get props => [...super.props, dueOn];
}
