import 'package:client_preferences/src/common/config/di/client_preferences_di.module.dart';
import 'package:client_preferences/src/common/data/datasources/settings_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_data_source.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [
    LegalDocumentsDataSource,
    SettingsDataSource,
    ApiClient,
    LocalStorage,
  ],
)
Future<void> configureClientPreferencesDependencies() async =>
    ClientPreferencesPackageModule().init(GetItHelper(GetIt.instance));
