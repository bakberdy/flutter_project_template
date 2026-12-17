// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/features/push/data/datasources/push_token_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';

/// `PUT` and `DELETE /v1/notifications/push-tokens/current` (BRQ-10 S1,
/// 4.7). Only a signed-in viewer is let in (`UNAUTHORIZED` 401). The token
/// the server holds, and every body it was sent, are readable.
class FakePushTokenRemoteDataSource implements PushTokenRemoteDataSource {
  FakePushTokenRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const registerOp = 'push_token.register';
  static const deleteOp = 'push_token.delete';

  /// Every body registered, oldest first (`token`, `platform`, `language`,
  /// `permission`).
  final List<DataMap> registrations = [];

  /// The token the server holds now; null after a delete.
  String? get registeredToken => registrations.isEmpty || _deleted
      ? null
      : registrations.last['token'] as String?;

  bool _deleted = false;

  void _requireSignedIn(String method) {
    if (_session.viewer.isSignedIn) return;
    throw fakeClientApiError(
      path: '/v1/notifications/push-tokens/current',
      method: method,
      statusCode: 401,
      errorCode: 'UNAUTHORIZED',
    );
  }

  @override
  Future<void> register(DataMap body) async {
    await FakeCallControl.instance.enter(registerOp);
    _requireSignedIn('PUT');
    registrations.add(Map.of(body));
    _deleted = false;
  }

  @override
  Future<void> delete() async {
    await FakeCallControl.instance.enter(deleteOp);
    _requireSignedIn('DELETE');
    _deleted = true;
  }
}
