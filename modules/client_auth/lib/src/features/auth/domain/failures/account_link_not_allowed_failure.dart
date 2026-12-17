import 'package:core/core.dart';

/// `ACCOUNT_LINK_NOT_ALLOWED`: this account cannot be linked to the owner
/// of the number (BRQ-01 A12, Story 101.4 D6).
final class AccountLinkNotAllowedFailure extends Failure {
  const AccountLinkNotAllowedFailure({required super.source, super.details});
}
