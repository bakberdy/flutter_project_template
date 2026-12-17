// The contracts of the data sources and services live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/commercial/data/datasources/commercial_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_profile/src/features/public_profile/data/datasources/public_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/profile/fake_app_settings_opener.dart';
import 'package:client_test_support/src/client_profile/profile/fake_commercial_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/profile/fake_own_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/profile/fake_photo_selector.dart';
import 'package:client_test_support/src/client_profile/profile/fake_profile_editor_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/profile/fake_profile_photos_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/profile/fake_profile_server.dart';
import 'package:client_test_support/src/client_profile/profile/fake_public_profile_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_profile/profile/fake_app_settings_opener.dart';
export 'package:client_test_support/src/client_profile/profile/fake_commercial_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/profile/fake_own_profile_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/profile/fake_photo_selector.dart';
export 'package:client_test_support/src/client_profile/profile/fake_profile_editor_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/profile/fake_profile_photos_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/profile/fake_profile_server.dart';
export 'package:client_test_support/src/client_profile/profile/fake_public_profile_remote_data_source.dart';

/// Registers the fakes of `client_profile` for own_profile, profile,
/// public_profile, profile_editor, profile_photos and commercial.
///
/// One [FakeProfileServer] keeps the profile data the five data sources
/// share (an edit, a photo or the Commercial switch changes what the own
/// profile loads next). The device photo picker and the "Open settings"
/// opener are faked at their service contracts (the plugins cannot run in a
/// widget test). Reach them with `sl<FakeProfileServer>()`,
/// `sl<FakePhotoSelector>()` and so on to seed or steer a test.
///
/// The current-user data source (`GET /v1/users/me`) is faked by
/// `client_auth_fakes.dart`: the environment owns it because it sets the
/// viewer.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its data-source contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// Owned by the client_profile (profile) worker: edit only `lib/src/client_profile/**`.
Future<void> registerProfileFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();
  final server = FakeProfileServer(sl, session);
  final editor = FakeProfileEditorRemoteDataSource(server, session);
  final photos = FakeProfilePhotosRemoteDataSource(server, session);
  final selector = FakePhotoSelector();
  final settings = FakeAppSettingsOpener();
  sl
    ..registerSingleton<FakeProfileServer>(server)
    ..registerSingleton<FakeProfileEditorRemoteDataSource>(editor)
    ..registerSingleton<FakeProfilePhotosRemoteDataSource>(photos)
    ..registerSingleton<FakePhotoSelector>(selector)
    ..registerSingleton<FakeAppSettingsOpener>(settings);
  await registerFake<OwnProfileRemoteDataSource>(
    sl,
    FakeOwnProfileRemoteDataSource(server, session),
  );
  await registerFake<PublicProfileRemoteDataSource>(
    sl,
    FakePublicProfileRemoteDataSource(server, session),
  );
  await registerFake<ProfileEditorRemoteDataSource>(sl, editor);
  await registerFake<ProfilePhotosRemoteDataSource>(sl, photos);
  await registerFake<CommercialRemoteDataSource>(
    sl,
    FakeCommercialRemoteDataSource(server, session),
  );
  await registerFake<PhotoSelector>(sl, selector);
  await registerFake<AppSettingsOpener>(sl, settings);
}
