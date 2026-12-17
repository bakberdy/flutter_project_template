// The contracts live in the modules' src/.
// ignore_for_file: implementation_imports

import 'package:client_plans/src/features/my_events/data/datasources/plans_remote_data_source.dart';
import 'package:client_plans/src/features/my_events/data/datasources/saved_events_remote_data_source.dart';
import 'package:client_test_support/src/client_plans/fake_plans_remote_data_source.dart';
import 'package:client_test_support/src/client_plans/fake_saved_events_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_plans/fake_plan_item.dart';
export 'package:client_test_support/src/client_plans/fake_plans_remote_data_source.dart';
export 'package:client_test_support/src/client_plans/fake_saved_event.dart';
export 'package:client_test_support/src/client_plans/fake_saved_events_remote_data_source.dart';

/// Registers the fakes of the `client_plans` data sources: My events
/// (`GET /v1/plans`) and the saved events (Q-SAVE).
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so each
/// fake is registered as the implementation of its contract: the module then
/// skips its real registration and the real repositories are built on the
/// fake. A test seeds through `sl<FakePlansRemoteDataSource>()` and
/// `sl<FakeSavedEventsRemoteDataSource>()`.
///
/// Owned by the client_plans worker: edit only `lib/src/client_plans/**`.
Future<void> registerClientPlansFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();
  final plans = FakePlansRemoteDataSource(session);
  final saved = FakeSavedEventsRemoteDataSource(session);
  sl
    ..registerSingleton<FakePlansRemoteDataSource>(plans)
    ..registerSingleton<FakeSavedEventsRemoteDataSource>(saved);
  await registerFake<PlansRemoteDataSource>(sl, plans);
  await registerFake<SavedEventsRemoteDataSource>(sl, saved);
}
