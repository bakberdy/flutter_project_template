import 'package:core/core.dart';

/// `USER_DELETED` (410): the account is deleted or pending deletion; the
/// response carries no data (BRQ-02 A2).
final class UserDeletedFailure extends Failure {
  const UserDeletedFailure({required super.source, super.details});
}
