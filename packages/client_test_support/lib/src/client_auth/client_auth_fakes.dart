// The contracts and samples of the module live in its src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/common/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_auth/src/common/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_store_repository.dart';
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/google_identity_provider.dart';
import 'package:client_test_support/src/client_auth/fake_app_store_repository.dart';
import 'package:client_test_support/src/client_auth/fake_device_info_service.dart';
import 'package:client_test_support/src/client_auth/sample/sample_accounts.dart';
import 'package:client_test_support/src/client_auth/sample/sample_app_config_data_source.dart';
import 'package:client_test_support/src/client_auth/sample/sample_apple_identity_provider.dart';
import 'package:client_test_support/src/client_auth/sample/sample_auth_data_source.dart';
import 'package:client_test_support/src/client_auth/sample/sample_consent_catalog.dart';
import 'package:client_test_support/src/client_auth/sample/sample_google_identity_provider.dart';
import 'package:client_test_support/src/client_auth/sample/sample_legal_document_text_data_source.dart';
import 'package:client_test_support/src/client_auth/sample/sample_legal_documents_data_source.dart';
import 'package:client_test_support/src/client_auth/sample/sample_phone_verification_data_source.dart';
import 'package:client_test_support/src/client_auth/sample/sample_registration_data_source.dart';
import 'package:client_test_support/src/client_auth/sample_viewer_bridge.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:core/core.dart' show DeviceInfoService;
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_auth/fake_app_store_repository.dart';
export 'package:client_test_support/src/client_auth/fake_browser_authorization_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_device_info_service.dart';
export 'package:client_test_support/src/client_auth/sample/sample_accounts.dart';
export 'package:client_test_support/src/client_auth/sample/sample_app_config_data_source.dart';
export 'package:client_test_support/src/client_auth/sample/sample_apple_identity_provider.dart';
export 'package:client_test_support/src/client_auth/sample/sample_auth_data_source.dart';
export 'package:client_test_support/src/client_auth/sample/sample_consent_catalog.dart';
export 'package:client_test_support/src/client_auth/sample/sample_google_identity_provider.dart';
export 'package:client_test_support/src/client_auth/sample/sample_legal_document_text_data_source.dart';
export 'package:client_test_support/src/client_auth/sample/sample_legal_documents_data_source.dart';
export 'package:client_test_support/src/client_auth/sample/sample_otp.dart';
export 'package:client_test_support/src/client_auth/sample/sample_phone_verification_data_source.dart';
export 'package:client_test_support/src/client_auth/sample/sample_registration_data_source.dart';
export 'package:client_test_support/src/client_auth/sample_viewer_bridge.dart';

/// Registers what `client_auth` needs in an environment: the module's own
/// sample data sources, under their contracts and under their own types, so a
/// test reaches their switches with `sl<SampleAuthDataSource>()` and the
/// like. The signed-in account is the viewer of the environment
/// (`SampleViewerBridge`).
///
/// Besides the samples:
///
/// - the device-side seams, since the plugins are not mocked:
///   `AppleIdentityProvider`, `GoogleIdentityProvider` (Apple is not offered
///   until a test sets `available`), `AppStoreRepository` and the
///   `DeviceInfoService` of the requests' device label.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start.
Future<void> registerClientAuthFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();
  // The plugins behind the device label answer nothing in a test.
  await registerFake<DeviceInfoService>(sl, FakeDeviceInfoService());

  final accounts = SampleAccounts(sl<SampleWorld>());
  SampleViewerBridge(session, accounts);
  sl.registerSingleton<SampleAccounts>(accounts);
  final catalog = SampleConsentCatalog();
  sl.registerSingleton<SampleConsentCatalog>(catalog);

  final appConfig = SampleAppConfigDataSource();
  sl.registerSingleton<SampleAppConfigDataSource>(appConfig);
  await registerFake<AppConfigRemoteDataSource>(sl, appConfig);

  final auth = SampleAuthDataSource(accounts);
  sl.registerSingleton<SampleAuthDataSource>(auth);
  await registerFake<AuthRemoteDataSource>(sl, auth);

  final phoneVerification = SamplePhoneVerificationDataSource(accounts);
  sl.registerSingleton<SamplePhoneVerificationDataSource>(phoneVerification);
  await registerFake<PhoneVerificationRemoteDataSource>(
    sl,
    phoneVerification,
  );

  final legalDocuments = SampleLegalDocumentsDataSource(catalog);
  sl.registerSingleton<SampleLegalDocumentsDataSource>(legalDocuments);
  await registerFake<LegalDocumentsRemoteDataSource>(sl, legalDocuments);

  final registration = SampleRegistrationDataSource(accounts, catalog);
  sl.registerSingleton<SampleRegistrationDataSource>(registration);
  await registerFake<RegistrationRemoteDataSource>(sl, registration);

  final legalText = SampleLegalDocumentTextDataSource(catalog);
  sl.registerSingleton<SampleLegalDocumentTextDataSource>(legalText);
  await registerFake<LegalDocumentTextRemoteDataSource>(sl, legalText);

  final apple = SampleAppleIdentityProvider()..available = false;
  sl.registerSingleton<SampleAppleIdentityProvider>(apple);
  await registerFake<AppleIdentityProvider>(sl, apple);

  final google = SampleGoogleIdentityProvider();
  sl.registerSingleton<SampleGoogleIdentityProvider>(google);
  await registerFake<GoogleIdentityProvider>(sl, google);

  final store = FakeAppStoreRepository();
  sl.registerSingleton<FakeAppStoreRepository>(store);
  await registerFake<AppStoreRepository>(sl, store);
}
