// The contracts of the data sources live in the modules' src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';
import 'package:client_notifications/src/common/data/datasources/push_token_data_source.dart';
import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart';
import 'package:client_preferences/src/common/data/datasources/settings_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_data_source.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/sample/sample_app_config_data_source.dart';
import 'package:client_test_support/src/client_notifications/sample/sample_notification_data_source.dart';
import 'package:client_test_support/src/client_notifications/sample/sample_notification_settings_data_source.dart';
import 'package:client_test_support/src/client_notifications/sample/sample_push_token_data_source.dart';
import 'package:client_test_support/src/client_preferences/sample/sample_documents_data_source.dart';
import 'package:client_test_support/src/client_preferences/sample/sample_settings_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_deletion_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/client_profile/sample/sample_avatar_files.dart';
import 'package:client_test_support/src/client_profile/sample/sample_data_export_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_own_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_profile_editor_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_profile_photos_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/sample/sample_sessions_remote_data_source.dart';
import 'package:client_test_support/src/core/sample/sample_api_error_interpreter.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';

/// Registers the sample data sources of everything an identity provider does
/// not answer, so the app runs with a real Keycloak and no product backend yet
/// (`apps/client_app/dev/sample_backend_main.dart`). The Keycloak parts of the
/// app answer the current user, log-out and session renewal.
///
/// Call it before the app builds its dependencies, in a development build
/// only. The samples answer for one sample account whoever signed in, so the
/// profile pages show sample data.
void registerSampleBackend(GetIt sl) {
  final world = SampleWorld();
  final calls = SampleCalls();
  final account = SampleAccountState(world);
  final avatars = SampleAvatarFiles();
  sl
    ..registerSingleton<ApiErrorInterpreter>(const SampleApiErrorInterpreter())
    ..registerSingleton<AppConfigRemoteDataSource>(SampleAppConfigDataSource())
    ..registerSingleton<DataExportRemoteDataSource>(
      SampleDataExportRemoteDataSource(account, calls),
    )
    ..registerSingleton<AccountDeletionRemoteDataSource>(
      SampleAccountDeletionRemoteDataSource(account, avatars, calls),
    )
    ..registerSingleton<OwnProfileRemoteDataSource>(
      SampleOwnProfileRemoteDataSource(account, calls),
    )
    ..registerSingleton<ProfileEditorRemoteDataSource>(
      SampleProfileEditorRemoteDataSource(account, calls),
    )
    ..registerSingleton<ProfilePhotosRemoteDataSource>(
      SampleProfilePhotosRemoteDataSource(account, avatars, calls),
    )
    ..registerSingleton<SessionsRemoteDataSource>(
      SampleSessionsRemoteDataSource(account, calls),
    )
    ..registerSingleton<SettingsDataSource>(SampleSettingsDataSource(world))
    ..registerSingleton<LegalDocumentsDataSource>(SampleDocumentsDataSource())
    ..registerSingleton<NotificationDataSource>(SampleNotificationDataSource())
    ..registerSingleton<NotificationSettingsDataSource>(
      SampleNotificationSettingsDataSource(),
    )
    ..registerSingleton<PushTokenDataSource>(SamplePushTokenDataSource());
}
