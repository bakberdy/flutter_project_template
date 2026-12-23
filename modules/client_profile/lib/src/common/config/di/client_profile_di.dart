import 'package:client_profile/src/common/config/di/client_profile_di.module.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [
    DataExportRemoteDataSource,
    AccountDeletionRemoteDataSource,
    OwnProfileRemoteDataSource,
    ProfileEditorRemoteDataSource,
    ProfilePhotosRemoteDataSource,
    SessionsRemoteDataSource,
    DeviceInfoRepository,
    LocalStorage,
    Lock,
    TokenStorage,
  ],
)
Future<void> configureClientProfileDependencies() async =>
    ClientProfilePackageModule().init(GetItHelper(GetIt.instance));
