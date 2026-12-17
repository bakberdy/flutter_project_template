import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the users section that other admin modules open (BRQ-13 S3).
/// Absolute paths below `/home`; the `...Segment` constants are the same
/// pages relative to the section, for its router.
abstract final class AdminUsersPaths {
  /// The staff view of one user. `caseId` is set when it is opened from a
  /// case, so the profile is read with `access_reason = case_review`.
  static const String profileSegment = 'profile/:userId';
  static const String profilePage = '/home/users/$profileSegment';

  static String profileOf(String userId, {String? caseId}) => buildClientPath(
    profilePage,
    params: {'userId': userId},
    query: {'caseId': caseId},
  );
}
