import 'package:client_app/di/app_di.module.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

/// Registers what the app adds to the container (`AppSessionModule`) on top of
/// the fake environment, in the order `configureDependencies` uses.
Future<void> registerAppObjects(GetIt sl) async {
  await ClientAppPackageModule().init(FakeAwareGetItHelper(sl));
}
