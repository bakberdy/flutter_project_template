import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/password_auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_auth/src/features/auth/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/providers/google_identity_provider.dart';
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';

/// The interfaces of the data sources of this module, for
/// `ensureNoSampleDataInProduction`: the app passes the lists of every module,
/// and a production build refuses to start while one of these is still a
/// `SampleDataSource`. Add a new data source interface here.
const clientAuthRemoteDataSources = <Type>[
  AuthRemoteDataSource,
  PasswordAuthRemoteDataSource,
  PhoneVerificationRemoteDataSource,
  RegistrationRemoteDataSource,
  LegalDocumentsRemoteDataSource,
  LegalDocumentTextRemoteDataSource,
  AppConfigRemoteDataSource,
  AppleIdentityProvider,
  GoogleIdentityProvider,
];
