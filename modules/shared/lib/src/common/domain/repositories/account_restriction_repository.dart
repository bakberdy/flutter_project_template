import 'package:shared/src/common/domain/entities/account_restriction.dart';

/// Keeps the details of the current account restriction in memory.
///
/// The details come from the places the repository delivers them: the
/// `account_restriction` of a sign-in or refresh response and the
/// `details` of an `ACCOUNT_SUSPENDED` / `ACCOUNT_BANNED` error. The
/// current-account request supplies only the status, so the profile module
/// merges the held details into the user. Never written to storage. It does
/// no I/O and cannot fail, so it keeps plain return types.
abstract interface class AccountRestrictionRepository {
  /// The held details; null when none are known.
  AccountRestriction? get current;

  /// Replaces the held details with [restriction].
  void hold(AccountRestriction restriction);

  /// Drops the held details.
  void clear();
}
