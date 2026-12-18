import 'package:core/core.dart';

/// `ACCOUNT_DELETION_PENDING`: the account is pending deletion, so the
/// sign-in is refused and the deletion state shows the date.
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
