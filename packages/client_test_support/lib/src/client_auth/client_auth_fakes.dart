// The contracts and samples of the module live in its src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_store_repository.dart';
import 'package:client_test_support/src/client_auth/fake_app_store_repository.dart';
import 'package:client_test_support/src/client_auth/fake_device_info_service.dart';
import 'package:client_test_support/src/client_auth/sample/sample_app_config_data_source.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:core/core.dart' show DeviceInfoService;
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_auth/fake_app_store_repository.dart';
export 'package:client_test_support/src/client_auth/fake_browser_authorization_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_device_info_service.dart';
export 'package:client_test_support/src/client_auth/fake_token.dart';
export 'package:client_test_support/src/client_auth/sample/sample_app_config_data_source.dart';

/// Registers what `client_auth` needs in an environment: the module's own
/// sample data source, under its contract and under its own type, so a test
/// reaches its switches with `sl<SampleAppConfigDataSource>()`.
///
/// Besides the sample, the device-side seams, since the plugins are not
/// mocked: `AppStoreRepository` and the `DeviceInfoService` of the requests'
/// device label.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start.
Future<void> registerClientAuthFakes(GetIt sl) async {
  // The plugins behind the device label answer nothing in a test.
  await registerFake<DeviceInfoService>(sl, FakeDeviceInfoService());

  final appConfig = SampleAppConfigDataSource();
  sl.registerSingleton<SampleAppConfigDataSource>(appConfig);
  await registerFake<AppConfigRemoteDataSource>(sl, appConfig);

  final store = FakeAppStoreRepository();
  sl.registerSingleton<FakeAppStoreRepository>(store);
  await registerFake<AppStoreRepository>(sl, store);
}
