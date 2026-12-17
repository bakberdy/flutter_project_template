import 'package:core/core.dart';

/// Tells whether a failure is the server refusing the signed-in role
/// (`403 FORBIDDEN`). Screens show the "Not available for your role" state
/// for it, not an error page (BRQ-13 R11; NFR-02).
extension AdminForbiddenX on Failure {
  bool get isForbidden => details?.statusCode == 403;
}
