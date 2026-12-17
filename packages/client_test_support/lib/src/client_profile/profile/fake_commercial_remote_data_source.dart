// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/commercial/data/datasources/commercial_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/profile/fake_profile_server.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `users_set_commercial_status` (BRQ-02 S7): the user turns "I organize
/// commercially" on or off; a badge a moderator set cannot be turned off
/// (409 `COMMERCIAL_SET_BY_MODERATOR`).
class FakeCommercialRemoteDataSource implements CommercialRemoteDataSource {
  FakeCommercialRemoteDataSource(this._server, this._session);

  final FakeProfileServer _server;
  final ClientViewerSession _session;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const setOp = 'commercial.set';

  @override
  Future<void> set({required bool isCommercial}) async {
    await FakeCallControl.instance.enter(setOp);
    const path = '/v1/users/me/commercial';
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        method: 'PUT',
        path: path,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    final own = _server.own;
    if (!isCommercial &&
        own.isCommercial &&
        own.commercialSetBy == 'moderator') {
      throw fakeClientApiError(
        method: 'PUT',
        path: path,
        statusCode: 409,
        errorCode: 'COMMERCIAL_SET_BY_MODERATOR',
      );
    }
    own
      ..isCommercial = isCommercial
      ..commercialSetBy = 'user';
  }
}
