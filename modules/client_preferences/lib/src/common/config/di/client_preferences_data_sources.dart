import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_data_source.dart';

/// The interfaces of the data sources of this module. The module ships no
/// implementation of them: the app registers its own, and checks at start
/// that each one is (`ensureRemoteDataSourcesRegistered`). Add a new data
/// source interface here.
const clientPreferencesRemoteDataSources = <Type>[
  LegalDocumentsDataSource,
  SettingsDataSource,
];
