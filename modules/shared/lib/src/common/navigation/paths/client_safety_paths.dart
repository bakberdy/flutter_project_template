import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the safety module that other modules open (BRQ-11).
abstract final class ClientSafetyPaths {
  /// Root paths over the whole app.
  static const String reportForm = '/report';
  static const String guestComplaint = '/complaint';
  static const String reportCase = '/report-case/:caseId';
  static const String decision = '/decision/:decisionId';
  static const String automatedDecision = '/automated-decision/:decisionId';
  static const String appeal = '/appeal/:appealCaseId';
  static const String block = '/block/:userId';
  static const String blockedUsers = '/blocked-users';

  /// [kind] is the `name` of `ReportTargetKind`; a signed-in user sees the
  /// report form, a guest the complaint channel.
  static String reportOf({
    required String kind,
    String? targetId,
    String? subject,
    String? authorId,
    String? authorName,
  }) => buildClientPath(
    reportForm,
    query: {
      'kind': kind,
      'targetId': targetId,
      'subject': subject,
      'authorId': authorId,
      'authorName': authorName,
    },
  );

  static String guestComplaintOf({
    required String kind,
    String? targetId,
    String? subject,
    String? authorId,
    String? authorName,
  }) => buildClientPath(
    guestComplaint,
    query: {
      'kind': kind,
      'targetId': targetId,
      'subject': subject,
      'authorId': authorId,
      'authorName': authorName,
    },
  );

  static String reportCaseOf(String caseId) =>
      buildClientPath(reportCase, params: {'caseId': caseId});

  static String decisionOf(String decisionId) =>
      buildClientPath(decision, params: {'decisionId': decisionId});

  static String automatedDecisionOf(String decisionId) =>
      buildClientPath(automatedDecision, params: {'decisionId': decisionId});

  /// [subject] is the `name` of `AppealSubject`.
  static String appealOf(String appealCaseId, {String? subject}) =>
      buildClientPath(
        appeal,
        params: {'appealCaseId': appealCaseId},
        query: {'subject': subject},
      );

  static String blockOf({
    required String userId,
    required String name,
    String? avatarUrl,
  }) => buildClientPath(
    block,
    params: {'userId': userId},
    query: {'name': name, 'avatarUrl': avatarUrl},
  );
}
