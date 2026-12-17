import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the events section that other admin modules open (BRQ-13 S4).
/// Absolute paths below `/home`; the `...Segment` constants are the same
/// pages relative to the section, for its router.
abstract final class AdminEventsPaths {
  /// The staff view of one event card. `caseId` is set when it is opened
  /// from a case.
  static const String eventSegment = ':eventId';
  static const String eventPage = '/home/events/$eventSegment';

  static String eventOf(String eventId, {String? caseId}) => buildClientPath(
    eventPage,
    params: {'eventId': eventId},
    query: {'caseId': caseId},
  );
}
