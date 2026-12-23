// The contracts of the services live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/common/data/datasources/profile_photo_local_data_source.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/app_settings_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/photo_selection_repository.dart';
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/in_memory_avatar_files.dart';
import 'package:client_test_support/src/client_profile/profile/fake_app_settings_repository.dart';
import 'package:client_test_support/src/client_profile/profile/fake_photo_selection_repository.dart';
import 'package:client_test_support/src/client_profile/profile/fake_profile_photo_local_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_deletion_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/client_profile/sample/sample_avatar_files.dart';
import 'package:client_test_support/src/client_profile/sample/sample_data_export_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_own_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_profile_editor_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_profile_photos_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_sessions_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_user_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/test_sample_calls.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

export 'package:client_test_support/src/client_profile/in_memory_avatar_files.dart';
export 'package:client_test_support/src/client_profile/profile/fake_app_settings_repository.dart';
export 'package:client_test_support/src/client_profile/profile/fake_photo_selection_repository.dart';
export 'package:client_test_support/src/client_profile/profile/fake_profile_photo_local_data_source.dart';
export 'package:client_test_support/src/client_profile/sample/sample_account_deletion_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
export 'package:client_test_support/src/client_profile/sample/sample_data_export_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/sample/sample_own_profile_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/sample/sample_profile_editor_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/sample/sample_profile_photos_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/sample/sample_sessions_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/sample/sample_user_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/test_sample_calls.dart';

/// Registers what `client_profile` needs around its sample data sources.
///
/// The data sources themselves are the module's own `Sample…` classes, which
/// the module registers; a test reaches one with `sl<SampleSessions…>()` or
/// steers them all through `sl<SampleCalls>()` and
/// `sl<SampleAccountState>()`. Only what the samples cannot do in a widget
/// test is replaced:
///
/// - [TestSampleCalls]: the switches, joined to `FakeCallControl`;
/// - [InMemoryAvatarFiles]: the picture, kept in memory;
/// - [FakePhotoSelectionRepository] and [FakeAppSettingsRepository]: the photo
///   library, the camera and the system settings, which are plugins;
/// - [FakeProfilePhotoLocalDataSource]: the photo files in the folders of the
///   app.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so each
/// registration replaces the module's own.
Future<void> registerProfileFakes(GetIt sl) async {
  final selector = FakePhotoSelectionRepository();
  final settings = FakeAppSettingsRepository();
  final avatars = InMemoryAvatarFiles();
  final photoFiles = FakeProfilePhotoLocalDataSource();
  sl
    ..registerSingleton<FakePhotoSelectionRepository>(selector)
    ..registerSingleton<FakeAppSettingsRepository>(settings)
    ..registerSingleton<FakeProfilePhotoLocalDataSource>(photoFiles)
    ..registerSingleton<InMemoryAvatarFiles>(avatars);
  final account = SampleAccountState(sl<SampleWorld>());
  sl.registerSingleton<SampleAccountState>(account);
  final calls = TestSampleCalls(sl<ClientViewerSession>(), () => account);
  await registerFake<SampleCalls>(sl, calls);
  await registerFake<SampleAvatarFiles>(sl, avatars);

  final dataExport = SampleDataExportRemoteDataSource(account, calls);
  sl.registerSingleton<SampleDataExportRemoteDataSource>(dataExport);
  await registerFake<DataExportRemoteDataSource>(sl, dataExport);

  final deletion = SampleAccountDeletionRemoteDataSource(
    account,
    avatars,
    calls,
  );
  sl.registerSingleton<SampleAccountDeletionRemoteDataSource>(deletion);
  await registerFake<AccountDeletionRemoteDataSource>(sl, deletion);

  final ownProfile = SampleOwnProfileRemoteDataSource(account, calls);
  sl.registerSingleton<SampleOwnProfileRemoteDataSource>(ownProfile);
  await registerFake<OwnProfileRemoteDataSource>(sl, ownProfile);

  final userProfile = SampleUserRemoteDataSource(account, calls);
  sl.registerSingleton<SampleUserRemoteDataSource>(userProfile);
  await registerFake<UserRemoteDataSource>(sl, userProfile);

  final editor = SampleProfileEditorRemoteDataSource(account, calls);
  sl.registerSingleton<SampleProfileEditorRemoteDataSource>(editor);
  await registerFake<ProfileEditorRemoteDataSource>(sl, editor);

  final photos = SampleProfilePhotosRemoteDataSource(account, avatars, calls);
  sl.registerSingleton<SampleProfilePhotosRemoteDataSource>(photos);
  await registerFake<ProfilePhotosRemoteDataSource>(sl, photos);

  final sessions = SampleSessionsRemoteDataSource(account, calls);
  sl.registerSingleton<SampleSessionsRemoteDataSource>(sessions);
  await registerFake<SessionsRemoteDataSource>(sl, sessions);
  await registerFake<PhotoSelectionRepository>(sl, selector);
  await registerFake<AppSettingsRepository>(sl, settings);
  await registerFake<ProfilePhotoLocalDataSource>(sl, photoFiles);
}
