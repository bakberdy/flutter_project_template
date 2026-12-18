// The contracts of the services live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_avatar_files.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_test_support/src/client_profile/in_memory_avatar_files.dart';
import 'package:client_test_support/src/client_profile/profile/fake_app_settings_opener.dart';
import 'package:client_test_support/src/client_profile/profile/fake_photo_selector.dart';
import 'package:client_test_support/src/client_profile/test_sample_behavior.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_profile/src/common/data/sample/sample_account_state.dart';
export 'package:client_profile/src/common/data/sample/sample_behavior.dart';
export 'package:client_profile/src/features/data_export/data/datasources/sample_data_export_remote_data_source.dart';
export 'package:client_profile/src/features/delete_account/data/datasources/sample_account_deletion_remote_data_source.dart';
export 'package:client_profile/src/features/own_profile/data/datasources/sample_own_profile_remote_data_source.dart';
export 'package:client_profile/src/features/profile/data/datasources/sample_user_profile_remote_data_source.dart';
export 'package:client_profile/src/features/profile_editor/data/datasources/sample_profile_editor_remote_data_source.dart';
export 'package:client_profile/src/features/profile_photos/data/datasources/sample_profile_photos_remote_data_source.dart';
export 'package:client_profile/src/features/sessions/data/datasources/sample_sessions_remote_data_source.dart';
export 'package:client_test_support/src/client_profile/in_memory_avatar_files.dart';
export 'package:client_test_support/src/client_profile/profile/fake_app_settings_opener.dart';
export 'package:client_test_support/src/client_profile/profile/fake_photo_selector.dart';
export 'package:client_test_support/src/client_profile/test_sample_behavior.dart';

/// Registers what `client_profile` needs around its sample data sources.
///
/// The data sources themselves are the module's own `Sample…` classes, which
/// the module registers; a test reaches one with `sl<SampleSessions…>()` or
/// steers them all through `sl<SampleBehavior>()` and
/// `sl<SampleAccountState>()`. Only what the samples cannot do in a widget
/// test is replaced:
///
/// - [TestSampleBehavior]: the switches, joined to `FakeCallControl`;
/// - [InMemoryAvatarFiles]: the picture, kept in memory;
/// - [FakePhotoSelector] and [FakeAppSettingsOpener]: the photo library, the
///   camera and the system settings, which are plugins.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so each
/// registration replaces the module's own.
Future<void> registerProfileFakes(GetIt sl) async {
  final selector = FakePhotoSelector();
  final settings = FakeAppSettingsOpener();
  final avatars = InMemoryAvatarFiles();
  sl
    ..registerSingleton<FakePhotoSelector>(selector)
    ..registerSingleton<FakeAppSettingsOpener>(settings)
    ..registerSingleton<InMemoryAvatarFiles>(avatars);
  await registerFake<SampleBehavior>(
    sl,
    TestSampleBehavior(
      sl<ClientViewerSession>(),
      () => sl<SampleAccountState>(),
    ),
  );
  await registerFake<SampleAvatarFiles>(sl, avatars);
  await registerFake<PhotoSelector>(sl, selector);
  await registerFake<AppSettingsOpener>(sl, settings);
}
