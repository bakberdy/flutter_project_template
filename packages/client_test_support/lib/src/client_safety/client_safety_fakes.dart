// The contracts of the data sources and services live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_safety/src/common/evidence/data/datasources/evidence_remote_data_source.dart';
import 'package:client_safety/src/features/blocks/data/datasources/blocks_remote_data_source.dart';
import 'package:client_safety/src/features/reports/data/datasources/guest_complaints_remote_data_source.dart';
import 'package:client_safety/src/features/reports/data/datasources/reports_remote_data_source.dart';
import 'package:client_safety/src/features/reports/domain/repositories/evidence_picker.dart';
import 'package:client_test_support/src/client_safety/safety/fake_blocks_remote_data_source.dart';
import 'package:client_test_support/src/client_safety/safety/fake_evidence_picker.dart';
import 'package:client_test_support/src/client_safety/safety/fake_evidence_remote_data_source.dart';
import 'package:client_test_support/src/client_safety/safety/fake_guest_complaints_remote_data_source.dart';
import 'package:client_test_support/src/client_safety/safety/fake_reports_remote_data_source.dart';
import 'package:client_test_support/src/client_safety/safety/fake_safety_server.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_safety/safety/fake_blocks_remote_data_source.dart';
export 'package:client_test_support/src/client_safety/safety/fake_evidence_picker.dart';
export 'package:client_test_support/src/client_safety/safety/fake_evidence_remote_data_source.dart';
export 'package:client_test_support/src/client_safety/safety/fake_guest_complaints_remote_data_source.dart';
export 'package:client_test_support/src/client_safety/safety/fake_reports_remote_data_source.dart';
export 'package:client_test_support/src/client_safety/safety/fake_safety_server.dart';

/// Registers the fakes of the `client_safety` data sources (reports, guest
/// complaints, evidence upload, blocks).
///
/// One [FakeSafetyServer] keeps the state the data sources share (a case
/// filed by the report form is the one the case screen reads). The device
/// gallery picker of the screenshots is faked at its service contract
/// (`EvidencePicker`: the plugin cannot run in a widget test). Reach them
/// with `sl<FakeSafetyServer>()` and `sl<FakeEvidencePicker>()` to seed or
/// steer a test.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its data-source contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// Owned by the client_safety worker: edit only `lib/src/client_safety/**`.
Future<void> registerClientSafetyFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();
  final server = FakeSafetyServer(session);
  final picker = FakeEvidencePicker();
  sl
    ..registerSingleton<FakeSafetyServer>(server)
    ..registerSingleton<FakeEvidencePicker>(picker);
  await registerFake<ReportsRemoteDataSource>(
    sl,
    FakeReportsRemoteDataSource(server, session),
  );
  await registerFake<GuestComplaintsRemoteDataSource>(
    sl,
    FakeGuestComplaintsRemoteDataSource(server),
  );
  await registerFake<BlocksRemoteDataSource>(
    sl,
    FakeBlocksRemoteDataSource(server, session),
  );
  await registerFake<EvidenceRemoteDataSource>(
    sl,
    FakeEvidenceRemoteDataSource(server, session),
  );
  await registerFake<EvidencePicker>(sl, picker);
}
