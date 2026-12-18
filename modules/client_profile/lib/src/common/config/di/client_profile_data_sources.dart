import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';

/// The interfaces of the data sources of this module, for
/// `ensureNoSampleDataInProduction`: the app passes the lists of every module,
/// and a production build refuses to start while one of these is still a
/// `SampleDataSource`. Add a new data source interface here.
const clientProfileRemoteDataSources = <Type>[
  DataExportRemoteDataSource,
  AccountDeletionRemoteDataSource,
  OwnProfileRemoteDataSource,
  UserProfileRemoteDataSource,
  ProfileEditorRemoteDataSource,
  ProfilePhotosRemoteDataSource,
  SessionsRemoteDataSource,
];
