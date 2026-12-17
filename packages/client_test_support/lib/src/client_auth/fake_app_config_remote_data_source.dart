// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/app_update/data/api/app_config_api.dart';
import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET /v1/app-config`: by default no update is required and no
/// maintenance is planned. A test sets [response] to show an update or a
/// maintenance notice.
class FakeAppConfigRemoteDataSource implements AppConfigRemoteDataSource {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const getConfigOp = 'app_config.get_config';

  /// What the server answers: no gate and no maintenance by default.
  AppConfigResponse response = const AppConfigResponse(versionGate: null);

  @override
  Future<AppConfigResponse> getConfig({bool force = false}) async {
    await FakeCallControl.instance.enter(getConfigOp);
    return response;
  }
}
