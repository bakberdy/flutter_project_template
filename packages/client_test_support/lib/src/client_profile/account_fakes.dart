// The contracts of the services live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/common/domain/repositories/external_link_repository.dart';
import 'package:client_test_support/src/client_profile/account/fake_external_link_repository.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_profile/account/account_test_helpers.dart';
export 'package:client_test_support/src/client_profile/account/fake_external_link_repository.dart';

/// Registers the system browser fake of `client_profile` (`url_launcher` is a
/// plugin and cannot run in a widget test). The account data sources are the
/// module's samples; see `registerProfileFakes`.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start.
Future<void> registerAccountFakes(GetIt sl) async {
  final launcher = FakeExternalLinkRepository();
  sl.registerSingleton<FakeExternalLinkRepository>(launcher);
  await registerFake<ExternalLinkRepository>(sl, launcher);
}
