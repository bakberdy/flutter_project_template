import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the moderation section that other admin modules open (BRQ-13
/// S1, S3). Absolute paths below `/home`; the `...Segment` constants are the
/// same pages relative to the section, for its router.
abstract final class AdminModerationPaths {
  /// A case of the queue; with `applyAction=true` it opens the action dialog
  /// once it is loaded (the one-step action from a user's profile).
  static const String caseSegment = 'cases/:caseId';
  static const String casePage = '/home/moderation/$caseSegment';

  /// The step that opens a `staff_report` case on a user and then the action
  /// dialog on it (BRQ-13 S3 step 2).
  static const String userActionSegment = 'user-action/:userId';
  static const String userActionPage = '/home/moderation/$userActionSegment';

  static String caseOf(String caseId, {bool applyAction = false}) =>
      buildClientPath(
        casePage,
        params: {'caseId': caseId},
        query: {'applyAction': applyAction ? 'true' : null},
      );

  static String userActionOf(String userId) =>
      buildClientPath(userActionPage, params: {'userId': userId});
}
