import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/common/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_auth/src/common/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/google_identity_provider.dart';

/// The data sources of the sign-in the app does itself (phone, Apple, Google
/// and registration). An app that signs people in through Keycloak needs none
/// of them.
const clientAuthOwnSignInDataSources = <Type>[
  AuthRemoteDataSource,
  PhoneVerificationRemoteDataSource,
  RegistrationRemoteDataSource,
  LegalDocumentsRemoteDataSource,
  LegalDocumentTextRemoteDataSource,
];

/// The interfaces of the data sources of this module. The module ships no
/// implementation of them: the app registers its own, and checks at start
/// that each one is (`ensureRemoteDataSourcesRegistered`). Add a new data
/// source interface here.
const clientAuthRemoteDataSources = <Type>[
  ...clientAuthOwnSignInDataSources,
  AppConfigRemoteDataSource,
  AppleIdentityProvider,
  GoogleIdentityProvider,
];
