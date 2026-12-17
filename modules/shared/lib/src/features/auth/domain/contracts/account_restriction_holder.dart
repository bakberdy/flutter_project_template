import 'package:shared/src/features/auth/domain/entities/account_restriction.dart';

/// Keeps the details of the current account restriction in memory (Story
/// 101.6, D2).
///
/// The details come from the places the contract delivers them: the
/// `account_restriction` of a sign-in or refresh response and the
/// `details` of an `ACCOUNT_SUSPENDED` / `ACCOUNT_BANNED` error. The
/// current-account request supplies only the status, so the profile module
/// merges the held details into the user. Never written to storage.
abstract interface class AccountRestrictionHolder {
  /// The held details; null when none are known.
  AccountRestriction? get current;

  /// Replaces the held details with [restriction].
  void hold(AccountRestriction restriction);

  /// Drops the held details.
  void clear();
}
