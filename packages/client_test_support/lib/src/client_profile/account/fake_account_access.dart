import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';

/// The server rule every account operation shares: a request needs a live
/// session. A guest has none, and a deletion-pending or deleted account has
/// none either (the server revoked every session when the deletion was
/// confirmed, BRQ-02 R7). A suspended or banned account keeps a restricted
/// session in which these operations are allowed (`x-allow-restricted-session`
/// of the contract), so it is let in.
void requireAccountSession(
  ClientViewerSession session, {
  required String path,
  String method = 'GET',
}) {
  final viewer = session.viewer;
  final alive =
      viewer.isSignedIn &&
      viewer.status != ClientAccountStatus.deletionPending &&
      viewer.status != ClientAccountStatus.deleted;
  if (alive) return;
  throw fakeClientApiError(
    path: path,
    method: method,
    statusCode: 401,
    errorCode: 'UNAUTHORIZED',
  );
}
