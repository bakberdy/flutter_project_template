import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_data_source.dart';

/// The interfaces of the data sources of this module, for
/// `ensureNoSampleDataInProduction`: the app passes the lists of every module,
/// and a production build refuses to start while one of these is still a
/// `SampleDataSource`. Add a new data source interface here.
const clientPreferencesRemoteDataSources = <Type>[
  LegalDocumentsDataSource,
  SettingsDataSource,
];
