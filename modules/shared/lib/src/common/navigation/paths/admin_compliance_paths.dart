import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the compliance section that other admin modules open (BRQ-13
/// A14). Absolute paths below `/home`; the `...Segment` constants are the
/// same pages relative to the section, for its router.
abstract final class AdminCompliancePaths {
  /// One security incident, opened from a staff alert.
  static const String incidentSegment = 'incidents/:incidentId';
  static const String incidentPage = '/home/compliance/$incidentSegment';

  static String incidentOf(String incidentId) =>
      buildClientPath(incidentPage, params: {'incidentId': incidentId});
}
