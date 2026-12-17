// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/my_requests/data/datasources/requests_remote_data_source.dart';
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/account/fake_account_deletion_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/account/fake_data_export_launcher.dart';
import 'package:client_test_support/src/client_profile/account/fake_data_export_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/account/fake_requests_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/account/fake_sessions_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_profile/account/account_test_helpers.dart';
export 'package:client_test_support/src/client_profile/account/fake_account_deletion_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/account/fake_data_export_launcher.dart';
export 'package:client_test_support/src/client_profile/account/fake_data_export_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/account/fake_requests_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/account/fake_sessions_remote_data_source.dart';

/// Registers the fakes of `client_profile` for account_status, data_export,
/// delete_account, my_requests and sessions.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its data-source contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// Each fake is also registered under its own type for seeding
/// (`sl<FakeSessionsRemoteDataSource>()`). The system browser of the export
/// link (`url_launcher`, a plugin) is faked at the module's
/// `DataExportLauncher` contract.
///
/// Owned by the client_profile (account) worker: edit only `lib/src/client_profile/**`.
Future<void> registerAccountFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();

  final sessions = FakeSessionsRemoteDataSource(session);
  sl.registerSingleton<FakeSessionsRemoteDataSource>(sessions);
  await registerFake<SessionsRemoteDataSource>(sl, sessions);

  final export = FakeDataExportRemoteDataSource(session);
  sl.registerSingleton<FakeDataExportRemoteDataSource>(export);
  await registerFake<DataExportRemoteDataSource>(sl, export);

  final launcher = FakeDataExportLauncher();
  sl.registerSingleton<FakeDataExportLauncher>(launcher);
  await registerFake<DataExportLauncher>(sl, launcher);

  final deletion = FakeAccountDeletionRemoteDataSource(session);
  sl.registerSingleton<FakeAccountDeletionRemoteDataSource>(deletion);
  await registerFake<AccountDeletionRemoteDataSource>(sl, deletion);

  final requests = FakeRequestsRemoteDataSource(session);
  sl.registerSingleton<FakeRequestsRemoteDataSource>(requests);
  await registerFake<RequestsRemoteDataSource>(sl, requests);
}
