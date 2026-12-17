// The contract of the data source lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_feed/src/common/feed_mode/data/datasources/feed_mode_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET` and `PATCH /v1/users/me/settings`, reduced to `feed_mode`
/// (BRQ-03 S2): the server keeps the mode of a signed-in user. A guest gets
/// 401 (a guest's mode lives on the device and never reaches the server).
class FakeFeedModeRemoteDataSource implements FeedModeRemoteDataSource {
  FakeFeedModeRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const readOp = 'feed_mode.read';
  static const writeOp = 'feed_mode.write';

  /// The mode the server holds for the signed-in user (`personalized` or
  /// `non_personalized`).
  String mode = 'personalized';

  void _requireSignedIn(String method) {
    if (_session.viewer.isSignedIn) return;
    throw fakeClientApiError(
      path: '/v1/users/me/settings',
      method: method,
      statusCode: 401,
      errorCode: 'UNAUTHORIZED',
    );
  }

  @override
  Future<String> readFeedMode() async {
    await FakeCallControl.instance.enter(readOp);
    _requireSignedIn('GET');
    return mode;
  }

  @override
  Future<String> writeFeedMode(String value) async {
    await FakeCallControl.instance.enter(writeOp);
    _requireSignedIn('PATCH');
    return mode = value;
  }
}
