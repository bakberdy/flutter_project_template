import 'package:core/core.dart';

/// `COMMERCIAL_SET_BY_MODERATOR`: a moderator set the Commercial label, so
/// the user cannot turn it off (BRQ-02 S7, Decision Q-USERS-3).
final class CommercialSetByModeratorFailure extends Failure {
  const CommercialSetByModeratorFailure({required super.source, super.details});
}
