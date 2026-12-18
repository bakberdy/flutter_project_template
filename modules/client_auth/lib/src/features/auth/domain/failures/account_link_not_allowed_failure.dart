import 'package:core/core.dart';

/// `ACCOUNT_LINK_NOT_ALLOWED`: this account cannot be linked to the owner
/// of the number.
final class AccountLinkNotAllowedFailure extends Failure {
  const AccountLinkNotAllowedFailure({required super.source, super.details});
}
