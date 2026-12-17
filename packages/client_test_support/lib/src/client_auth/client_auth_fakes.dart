// The contracts of the data sources live in the modules' src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/store_opener.dart';
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_auth/src/features/auth/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/providers/google_identity_provider.dart';
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_auth/src/features/risk_acknowledgment/data/datasources/risk_acknowledgment_remote_data_source.dart';
import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_app_config_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_apple_identity_provider.dart';
import 'package:client_test_support/src/client_auth/fake_auth_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_device_info_service.dart';
import 'package:client_test_support/src/client_auth/fake_google_identity_provider.dart';
import 'package:client_test_support/src/client_auth/fake_legal_document_text_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_legal_documents_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_phone_verification_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_registration_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_risk_acknowledgment_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_store_opener.dart';
import 'package:client_test_support/src/client_auth/fake_user_profile_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:core/core.dart' show DeviceInfoService;
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_auth/fake_app_config_remote_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_apple_identity_provider.dart';
export 'package:client_test_support/src/client_auth/fake_auth_remote_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_device_info_service.dart';
export 'package:client_test_support/src/client_auth/fake_google_identity_provider.dart';
export 'package:client_test_support/src/client_auth/fake_legal_document_text_remote_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_legal_documents_remote_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_phone_verification_remote_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_registration_remote_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_risk_acknowledgment_remote_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_store_opener.dart';
export 'package:client_test_support/src/client_auth/fake_user_profile_remote_data_source.dart';

/// Registers the fakes of `client_auth` that the environment needs to set
/// the viewer, and the app configuration:
///
/// - `UserProfileRemoteDataSource` (the current user, sign-out): the viewer;
/// - `RiskAcknowledgmentRemoteDataSource`: the risk-acknowledgment state;
/// - `AppConfigRemoteDataSource`: no update, no maintenance.
///
/// And the rest of the module, so its screens run on the real container:
///
/// - `AuthRemoteDataSource` (SMS code, Apple, Google), seeded with
///   `seedAccount` and `linkProvider`;
/// - `PhoneVerificationRemoteDataSource`, `RegistrationRemoteDataSource`,
///   `LegalDocumentsRemoteDataSource`, `LegalDocumentTextRemoteDataSource`;
/// - the device-side seams, since the plugins are not mocked:
///   `AppleIdentityProvider`, `GoogleIdentityProvider` (neither is offered
///   until a test sets `available`), `StoreOpener` and the
///   `DeviceInfoService` of the requests' device label.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start. Owned
/// by the `client_auth` worker: edit only `lib/src/client_auth/**`.
Future<void> registerClientAuthFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();
  await registerFake<UserProfileRemoteDataSource>(
    sl,
    FakeUserProfileRemoteDataSource(session),
  );
  final riskAcknowledgment = FakeRiskAcknowledgmentRemoteDataSource(session);
  // Under its own type too, for a test to read what was accepted.
  sl.registerSingleton<FakeRiskAcknowledgmentRemoteDataSource>(
    riskAcknowledgment,
  );
  await registerFake<RiskAcknowledgmentRemoteDataSource>(
    sl,
    riskAcknowledgment,
  );
  final appConfig = FakeAppConfigRemoteDataSource();
  // Under its own type too, for a test to set the version gate.
  sl.registerSingleton<FakeAppConfigRemoteDataSource>(appConfig);
  await registerFake<AppConfigRemoteDataSource>(sl, appConfig);

  // The plugins behind the device label answer nothing in a test.
  await registerFake<DeviceInfoService>(sl, FakeDeviceInfoService());

  final auth = FakeAuthRemoteDataSource(session);
  sl.registerSingleton<FakeAuthRemoteDataSource>(auth);
  await registerFake<AuthRemoteDataSource>(sl, auth);

  final phoneVerification = FakePhoneVerificationRemoteDataSource(session);
  sl.registerSingleton<FakePhoneVerificationRemoteDataSource>(
    phoneVerification,
  );
  await registerFake<PhoneVerificationRemoteDataSource>(
    sl,
    phoneVerification,
  );

  final legalDocuments = FakeLegalDocumentsRemoteDataSource();
  sl.registerSingleton<FakeLegalDocumentsRemoteDataSource>(legalDocuments);
  await registerFake<LegalDocumentsRemoteDataSource>(sl, legalDocuments);

  final registration = FakeRegistrationRemoteDataSource(
    session,
    legalDocuments,
  );
  sl.registerSingleton<FakeRegistrationRemoteDataSource>(registration);
  await registerFake<RegistrationRemoteDataSource>(sl, registration);

  final legalText = FakeLegalDocumentTextRemoteDataSource();
  sl.registerSingleton<FakeLegalDocumentTextRemoteDataSource>(legalText);
  await registerFake<LegalDocumentTextRemoteDataSource>(sl, legalText);

  final apple = FakeAppleIdentityProvider();
  sl.registerSingleton<FakeAppleIdentityProvider>(apple);
  await registerFake<AppleIdentityProvider>(sl, apple);

  final google = FakeGoogleIdentityProvider();
  sl.registerSingleton<FakeGoogleIdentityProvider>(google);
  await registerFake<GoogleIdentityProvider>(sl, google);

  final store = FakeStoreOpener();
  sl.registerSingleton<FakeStoreOpener>(store);
  await registerFake<StoreOpener>(sl, store);
}
