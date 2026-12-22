import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';

/// The interfaces of the data sources of this module. The module ships no
/// implementation of them: the app registers its own, and checks at start
/// that each one is (`ensureRemoteDataSourcesRegistered`). Add a new data
/// source interface here.
const clientAuthRemoteDataSources = <Type>[AppConfigRemoteDataSource];
