import 'package:shared/src/features/current_user/data/datasources/user_remote_data_source.dart';

/// The interfaces of the data sources of this package. The package ships no
/// implementation of them: the app registers its own, and checks at start
/// that each one is (`ensureRemoteDataSourcesRegistered`). Add a new data
/// source interface here.
const sharedRemoteDataSources = <Type>[
  UserRemoteDataSource,
];
