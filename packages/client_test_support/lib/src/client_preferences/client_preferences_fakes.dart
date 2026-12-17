// Fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_preferences/src/features/legal_documents/data/datasources/published_legal_documents_remote_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_remote_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/system_app_language_data_source.dart';
import 'package:client_test_support/src/client_preferences/fake_published_legal_documents_remote_data_source.dart';
import 'package:client_test_support/src/client_preferences/fake_settings_remote_data_source.dart';
import 'package:client_test_support/src/client_preferences/fake_system_app_language_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_preferences/fake_published_legal_documents_remote_data_source.dart';
export 'package:client_test_support/src/client_preferences/fake_settings_remote_data_source.dart';
export 'package:client_test_support/src/client_preferences/fake_system_app_language_data_source.dart';

/// Registers the fakes of the `client_preferences` data sources:
///
/// - `SettingsRemoteDataSource` (user settings and consents,
///   `FakeSettingsRemoteDataSource`; seed the marketing opt-in with
///   `sl<FakeSettingsRemoteDataSource>().seedMarketingOptIn()`);
/// - `SystemAppLanguageDataSource` (the per-app language of the operating
///   system, a platform channel), `FakeSystemAppLanguageDataSource`;
/// - `PublishedLegalDocumentsRemoteDataSource` (the legal documents list and
///   pages), `FakePublishedLegalDocumentsRemoteDataSource`.
///
/// `UserPreferencesLocalDataSource` and `LegalDocumentsLocalDataSource` are
/// not faked: they run on the in-memory storage the environment provides.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so each
/// fake is registered as the implementation of its contract and under its own
/// type for seeding. Do not resolve module classes here.
///
/// Owned by the client_preferences worker: edit only `lib/src/client_preferences/**`.
Future<void> registerClientPreferencesFakes(GetIt sl) async {
  final settings = FakeSettingsRemoteDataSource(sl<ClientViewerSession>());
  sl.registerSingleton<FakeSettingsRemoteDataSource>(settings);
  await registerFake<SettingsRemoteDataSource>(sl, settings);

  final systemLanguage = FakeSystemAppLanguageDataSource();
  sl.registerSingleton<FakeSystemAppLanguageDataSource>(systemLanguage);
  await registerFake<SystemAppLanguageDataSource>(sl, systemLanguage);

  final legalDocuments = FakePublishedLegalDocumentsRemoteDataSource();
  sl.registerSingleton<FakePublishedLegalDocumentsRemoteDataSource>(
    legalDocuments,
  );
  await registerFake<PublishedLegalDocumentsRemoteDataSource>(
    sl,
    legalDocuments,
  );
}
