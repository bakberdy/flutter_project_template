// The contracts live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/common/invitations/data/datasources/invitation_remote_data_source.dart';
import 'package:client_events/src/common/invitations/domain/repositories/system_share.dart';
import 'package:client_events/src/features/event_page/data/datasources/event_page_remote_data_source.dart';
import 'package:client_events/src/features/event_page/data/datasources/participation_remote_data_source.dart';
import 'package:client_events/src/features/event_page/domain/repositories/device_calendar.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_members_repository.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_save_repository.dart';
import 'package:client_test_support/src/client_events/event_page/fake_device_calendar.dart';
import 'package:client_test_support/src/client_events/event_page/fake_event_members_repository.dart';
import 'package:client_test_support/src/client_events/event_page/fake_event_page_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_page/fake_event_save_repository.dart';
import 'package:client_test_support/src/client_events/event_page/fake_event_world.dart';
import 'package:client_test_support/src/client_events/event_page/fake_invitation_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_page/fake_participation_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_page/fake_system_share.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'event_page/fake_device_calendar.dart';
export 'event_page/fake_event_members_repository.dart';
export 'event_page/fake_event_page_remote_data_source.dart';
export 'event_page/fake_event_save_repository.dart';
export 'event_page/fake_event_world.dart';
export 'event_page/fake_invitation_remote_data_source.dart';
export 'event_page/fake_participation_remote_data_source.dart';
export 'event_page/fake_system_share.dart';

/// Registers the fakes of `client_events` for the features `event_page`,
/// `sharing`, `common/invitations` and `common/participation`.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its data-source contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// The event page, the participation and the invitation fakes share one
/// [FakeEventWorld] (`sl<FakeEventWorld>()`): seed an event there with
/// `seedEvent` and every screen sees it according to the viewer. The saved
/// flag and the members list have no data source contract, so they are faked
/// at the repository contract; the OS share sheet and the OS calendar at the
/// module's service contract (the plugins are not mocked).
///
/// Owned by the client_events (event page) worker: edit only `lib/src/client_events/**`.
Future<void> registerEventPageFakes(GetIt sl) async {
  final world = FakeEventWorld(sl<ClientViewerSession>());
  sl.registerSingleton<FakeEventWorld>(world);
  await _register(sl, world);
}

Future<void> _register(GetIt sl, FakeEventWorld world) async {
  final eventPage = FakeEventPageRemoteDataSource(world);
  final participation = FakeParticipationRemoteDataSource(world);
  final invitations = FakeInvitationRemoteDataSource(world);
  final save = FakeEventSaveRepository(world);
  final members = FakeEventMembersRepository(world);
  final share = FakeSystemShare();
  final calendar = FakeDeviceCalendar();
  sl
    ..registerSingleton<FakeEventPageRemoteDataSource>(eventPage)
    ..registerSingleton<FakeParticipationRemoteDataSource>(participation)
    ..registerSingleton<FakeInvitationRemoteDataSource>(invitations)
    ..registerSingleton<FakeEventSaveRepository>(save)
    ..registerSingleton<FakeEventMembersRepository>(members)
    ..registerSingleton<FakeSystemShare>(share)
    ..registerSingleton<FakeDeviceCalendar>(calendar);
  await registerFake<EventPageRemoteDataSource>(sl, eventPage);
  await registerFake<ParticipationRemoteDataSource>(sl, participation);
  await registerFake<InvitationRemoteDataSource>(sl, invitations);
  await registerFake<EventSaveRepository>(sl, save);
  await registerFake<EventMembersRepository>(sl, members);
  await registerFake<SystemShare>(sl, share);
  await registerFake<DeviceCalendar>(sl, calendar);
}
