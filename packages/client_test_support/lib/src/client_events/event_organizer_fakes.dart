// The contracts of the data sources live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_editor/data/datasources/event_author_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_cancel_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_edit_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_photo_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_place_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_publish_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart';
import 'package:client_events/src/features/event_organizer/data/datasources/event_roster_remote_data_source.dart';
import 'package:client_events/src/features/event_organizer/data/datasources/join_request_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_editor/fake_event_author_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_editor/fake_event_cancel_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_editor/fake_event_edit_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_editor/fake_event_photo_picker.dart';
import 'package:client_test_support/src/client_events/event_editor/fake_event_photo_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_editor/fake_event_place_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_editor/fake_event_publish_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_editor/forwarding_before_first_join_gate.dart';
import 'package:client_test_support/src/client_events/event_organizer/fake_event_roster_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_organizer/fake_join_request_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_organizer/fake_organizer_events.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

export 'package:client_test_support/src/client_events/event_editor/fake_event_author_remote_data_source.dart';
export 'package:client_test_support/src/client_events/event_editor/fake_event_cancel_remote_data_source.dart';
export 'package:client_test_support/src/client_events/event_editor/fake_event_edit_remote_data_source.dart';
export 'package:client_test_support/src/client_events/event_editor/fake_event_photo_picker.dart';
export 'package:client_test_support/src/client_events/event_editor/fake_event_photo_remote_data_source.dart';
export 'package:client_test_support/src/client_events/event_editor/fake_event_place_remote_data_source.dart';
export 'package:client_test_support/src/client_events/event_editor/fake_event_publish_remote_data_source.dart';
export 'package:client_test_support/src/client_events/event_editor/forwarding_before_first_join_gate.dart';
export 'package:client_test_support/src/client_events/event_organizer/fake_event_roster_remote_data_source.dart';
export 'package:client_test_support/src/client_events/event_organizer/fake_join_request_remote_data_source.dart';
export 'package:client_test_support/src/client_events/event_organizer/fake_organizer_events.dart';

/// Registers the fakes of `client_events` for the features `event_editor` and
/// `event_organizer`: the edit, publish, cancel, photo and place data sources
/// of the editor, the device photo picker (a plugin), and the join request
/// and roster data sources of the organizer screen. They share one
/// [FakeOrganizerEvents] (registered under its own type for seeding), so a
/// publication shows in the editor and a cancellation closes the requests.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its data-source contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// Owned by the client_events (organizer) worker: edit only
/// `lib/src/client_events/**`.
Future<void> registerEventOrganizerFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();
  // The publish use case reads the gate from the container, where the real
  // app registers it; the test pump only provides it to the widget tree.
  if (!sl.isRegistered<BeforeFirstJoinGate>()) {
    sl.registerSingleton<BeforeFirstJoinGate>(ForwardingBeforeFirstJoinGate());
  }
  final events = FakeOrganizerEvents(session);
  sl.registerSingleton<FakeOrganizerEvents>(events);

  final edit = FakeEventEditRemoteDataSource(events);
  sl.registerSingleton<FakeEventEditRemoteDataSource>(edit);
  await registerFake<EventEditRemoteDataSource>(sl, edit);

  final publish = FakeEventPublishRemoteDataSource(session, events);
  sl.registerSingleton<FakeEventPublishRemoteDataSource>(publish);
  await registerFake<EventPublishRemoteDataSource>(sl, publish);

  final cancel = FakeEventCancelRemoteDataSource(events);
  sl.registerSingleton<FakeEventCancelRemoteDataSource>(cancel);
  await registerFake<EventCancelRemoteDataSource>(sl, cancel);

  final photos = FakeEventPhotoRemoteDataSource();
  sl.registerSingleton<FakeEventPhotoRemoteDataSource>(photos);
  await registerFake<EventPhotoRemoteDataSource>(sl, photos);

  final picker = FakeEventPhotoPicker();
  sl.registerSingleton<FakeEventPhotoPicker>(picker);
  await registerFake<EventPhotoPicker>(sl, picker);

  final author = FakeEventAuthorRemoteDataSource();
  sl.registerSingleton<FakeEventAuthorRemoteDataSource>(author);
  await registerFake<EventAuthorRemoteDataSource>(sl, author);

  final places = FakeEventPlaceRemoteDataSource();
  sl.registerSingleton<FakeEventPlaceRemoteDataSource>(places);
  await registerFake<EventPlaceRemoteDataSource>(sl, places);

  final requests = FakeJoinRequestRemoteDataSource(events);
  sl.registerSingleton<FakeJoinRequestRemoteDataSource>(requests);
  await registerFake<JoinRequestRemoteDataSource>(sl, requests);

  final roster = FakeEventRosterRemoteDataSource(events);
  sl.registerSingleton<FakeEventRosterRemoteDataSource>(roster);
  await registerFake<EventRosterRemoteDataSource>(sl, roster);
}
