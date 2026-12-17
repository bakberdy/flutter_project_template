// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_profile/src/common/domain/data_export_downloader.dart'
    as _i67;
import 'package:client_profile/src/common/domain/own_profile_changes.dart'
    as _i122;
import 'package:client_profile/src/features/account_status/data/storage/in_memory_account_restriction_holder.dart'
    as _i82;
import 'package:client_profile/src/features/commercial/data/api/commercial_api.dart'
    as _i105;
import 'package:client_profile/src/features/commercial/data/datasources/commercial_remote_data_source.dart'
    as _i794;
import 'package:client_profile/src/features/commercial/data/di/commercial_api_module.dart'
    as _i539;
import 'package:client_profile/src/features/commercial/data/repositories/commercial_repository_impl.dart'
    as _i819;
import 'package:client_profile/src/features/commercial/domain/repositories/commercial_repository.dart'
    as _i899;
import 'package:client_profile/src/features/commercial/domain/usecases/set_commercial_status_use_case.dart'
    as _i725;
import 'package:client_profile/src/features/commercial/presentation/blocs/commercial/commercial_bloc.dart'
    as _i627;
import 'package:client_profile/src/features/data_export/data/api/data_export_api.dart'
    as _i27;
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart'
    as _i140;
import 'package:client_profile/src/features/data_export/data/di/data_export_api_module.dart'
    as _i789;
import 'package:client_profile/src/features/data_export/data/repositories/data_export_repository_impl.dart'
    as _i946;
import 'package:client_profile/src/features/data_export/data/services/local_data_export_id_store.dart'
    as _i168;
import 'package:client_profile/src/features/data_export/data/services/url_launcher_data_export_launcher.dart'
    as _i199;
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart'
    as _i210;
import 'package:client_profile/src/features/data_export/domain/services/use_case_data_export_downloader.dart'
    as _i352;
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart'
    as _i263;
import 'package:client_profile/src/features/data_export/domain/usecases/open_data_export_use_case.dart'
    as _i802;
import 'package:client_profile/src/features/data_export/domain/usecases/request_data_export_use_case.dart'
    as _i343;
import 'package:client_profile/src/features/data_export/presentation/blocs/data_export/data_export_bloc.dart'
    as _i74;
import 'package:client_profile/src/features/delete_account/data/api/account_deletion_api.dart'
    as _i477;
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart'
    as _i418;
import 'package:client_profile/src/features/delete_account/data/di/account_deletion_api_module.dart'
    as _i426;
import 'package:client_profile/src/features/delete_account/data/repositories/account_deletion_repository_impl.dart'
    as _i759;
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart'
    as _i450;
import 'package:client_profile/src/features/delete_account/domain/repositories/account_deletion_repository.dart'
    as _i555;
import 'package:client_profile/src/features/delete_account/domain/usecases/load_deletion_preview_use_case.dart'
    as _i705;
import 'package:client_profile/src/features/delete_account/domain/usecases/submit_account_deletion_use_case.dart'
    as _i981;
import 'package:client_profile/src/features/delete_account/presentation/blocs/delete_account/delete_account_bloc.dart'
    as _i690;
import 'package:client_profile/src/features/my_requests/data/api/requests_api.dart'
    as _i867;
import 'package:client_profile/src/features/my_requests/data/datasources/requests_remote_data_source.dart'
    as _i1060;
import 'package:client_profile/src/features/my_requests/data/di/requests_api_module.dart'
    as _i611;
import 'package:client_profile/src/features/my_requests/data/repositories/requests_repository_impl.dart'
    as _i692;
import 'package:client_profile/src/features/my_requests/domain/repositories/requests_repository.dart'
    as _i351;
import 'package:client_profile/src/features/my_requests/domain/usecases/cancel_request_use_case.dart'
    as _i1062;
import 'package:client_profile/src/features/my_requests/domain/usecases/download_request_export_use_case.dart'
    as _i776;
import 'package:client_profile/src/features/my_requests/domain/usecases/get_request_detail_use_case.dart'
    as _i395;
import 'package:client_profile/src/features/my_requests/domain/usecases/get_request_summary_use_case.dart'
    as _i1054;
import 'package:client_profile/src/features/my_requests/domain/usecases/get_requests_use_case.dart'
    as _i478;
import 'package:client_profile/src/features/my_requests/presentation/blocs/my_requests/my_requests_bloc.dart'
    as _i273;
import 'package:client_profile/src/features/my_requests/presentation/blocs/request_action/request_action_bloc.dart'
    as _i211;
import 'package:client_profile/src/features/my_requests/presentation/blocs/request_detail/request_detail_bloc.dart'
    as _i364;
import 'package:client_profile/src/features/my_requests/presentation/blocs/requests_summary/requests_summary_bloc.dart'
    as _i1011;
import 'package:client_profile/src/features/own_profile/data/api/own_profile_api.dart'
    as _i529;
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart'
    as _i270;
import 'package:client_profile/src/features/own_profile/data/di/own_profile_api_module.dart'
    as _i215;
import 'package:client_profile/src/features/own_profile/data/repositories/own_profile_repository_impl.dart'
    as _i1056;
import 'package:client_profile/src/features/own_profile/domain/repositories/own_profile_repository.dart'
    as _i525;
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart'
    as _i897;
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart'
    as _i707;
import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart'
    as _i694;
import 'package:client_profile/src/features/profile/data/di/sign_out_hooks_module.dart'
    as _i347;
import 'package:client_profile/src/features/profile/data/repositories/user_profile_repository_impl.dart'
    as _i328;
import 'package:client_profile/src/features/profile/domain/repositories/user_profile_repository.dart'
    as _i569;
import 'package:client_profile/src/features/profile/domain/usecases/get_current_user_use_case.dart'
    as _i225;
import 'package:client_profile/src/features/profile/domain/usecases/log_out_use_case.dart'
    as _i527;
import 'package:client_profile/src/features/profile/presentation/blocs/user/user_bloc.dart'
    as _i100;
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile/user_profile_bloc.dart'
    as _i922;
import 'package:client_profile/src/features/profile_editor/data/api/profile_editor_api.dart'
    as _i554;
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart'
    as _i262;
import 'package:client_profile/src/features/profile_editor/data/di/profile_editor_api_module.dart'
    as _i849;
import 'package:client_profile/src/features/profile_editor/data/repositories/profile_editor_repository_impl.dart'
    as _i365;
import 'package:client_profile/src/features/profile_editor/domain/repositories/profile_editor_repository.dart'
    as _i363;
import 'package:client_profile/src/features/profile_editor/domain/usecases/load_profile_editor_use_case.dart'
    as _i336;
import 'package:client_profile/src/features/profile_editor/domain/usecases/save_profile_use_case.dart'
    as _i455;
import 'package:client_profile/src/features/profile_editor/presentation/blocs/profile_editor/profile_editor_bloc.dart'
    as _i47;
import 'package:client_profile/src/features/profile_photos/data/api/profile_photos_api.dart'
    as _i321;
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart'
    as _i372;
import 'package:client_profile/src/features/profile_photos/data/di/profile_photos_api_module.dart'
    as _i549;
import 'package:client_profile/src/features/profile_photos/data/repositories/profile_photos_repository_impl.dart'
    as _i99;
import 'package:client_profile/src/features/profile_photos/data/services/app_settings_opener_impl.dart'
    as _i124;
import 'package:client_profile/src/features/profile_photos/data/services/image_picker_photo_selector.dart'
    as _i503;
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart'
    as _i632;
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart'
    as _i691;
import 'package:client_profile/src/features/profile_photos/domain/usecases/describe_photo_use_case.dart'
    as _i318;
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart'
    as _i116;
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart'
    as _i1013;
import 'package:client_profile/src/features/profile_photos/domain/usecases/restore_photo_use_case.dart'
    as _i150;
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart'
    as _i29;
import 'package:client_profile/src/features/public_profile/data/api/public_profile_api.dart'
    as _i585;
import 'package:client_profile/src/features/public_profile/data/datasources/public_profile_remote_data_source.dart'
    as _i248;
import 'package:client_profile/src/features/public_profile/data/di/public_profile_api_module.dart'
    as _i1003;
import 'package:client_profile/src/features/public_profile/data/repositories/public_profile_repository_impl.dart'
    as _i914;
import 'package:client_profile/src/features/public_profile/domain/repositories/public_profile_repository.dart'
    as _i295;
import 'package:client_profile/src/features/public_profile/domain/usecases/get_public_profile_use_case.dart'
    as _i419;
import 'package:client_profile/src/features/public_profile/presentation/blocs/public_profile/public_profile_bloc.dart'
    as _i176;
import 'package:client_profile/src/features/sessions/data/api/sessions_api.dart'
    as _i661;
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart'
    as _i279;
import 'package:client_profile/src/features/sessions/data/di/sessions_api_module.dart'
    as _i697;
import 'package:client_profile/src/features/sessions/data/repositories/sessions_repository_impl.dart'
    as _i814;
import 'package:client_profile/src/features/sessions/domain/repositories/sessions_repository.dart'
    as _i481;
import 'package:client_profile/src/features/sessions/domain/usecases/get_sessions_use_case.dart'
    as _i956;
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_other_sessions_use_case.dart'
    as _i685;
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_session_use_case.dart'
    as _i764;
import 'package:client_profile/src/features/sessions/presentation/blocs/sessions/sessions_bloc.dart'
    as _i186;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientProfilePackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final signOutHooksModule = _$SignOutHooksModule();
    final commercialApiModule = _$CommercialApiModule();
    final dataExportApiModule = _$DataExportApiModule();
    final accountDeletionApiModule = _$AccountDeletionApiModule();
    final requestsApiModule = _$RequestsApiModule();
    final ownProfileApiModule = _$OwnProfileApiModule();
    final profileEditorApiModule = _$ProfileEditorApiModule();
    final profilePhotosApiModule = _$ProfilePhotosApiModule();
    final publicProfileApiModule = _$PublicProfileApiModule();
    final sessionsApiModule = _$SessionsApiModule();
    gh.lazySingleton<_i122.OwnProfileChanges>(() => _i122.OwnProfileChanges());
    gh.lazySingleton<_i811.SignOutHooks>(
      () => signOutHooksModule.signOutHooks(),
    );
    gh.singleton<_i632.AppSettingsOpener>(
      () => const _i124.AppSettingsOpenerImpl(),
    );
    gh.singleton<_i632.PhotoSelector>(
      () => const _i503.ImagePickerPhotoSelector(),
    );
    gh.lazySingleton<_i1062.CancelRequestUseCase>(
      () => _i1062.CancelRequestUseCase(gh<_i811.JoinRequestCanceller>()),
    );
    gh.singleton<_i694.UserProfileRemoteDataSource>(
      () => _i694.UserProfileRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i210.DataExportLauncher>(
      () => const _i199.UrlLauncherDataExportLauncher(),
    );
    gh.lazySingleton<_i105.CommercialApi>(
      () => commercialApiModule.commercialApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i27.DataExportApi>(
      () => dataExportApiModule.dataExportApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i477.AccountDeletionApi>(
      () => accountDeletionApiModule.accountDeletionApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i867.RequestsApi>(
      () => requestsApiModule.requestsApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i529.OwnProfileApi>(
      () => ownProfileApiModule.ownProfileApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i554.ProfileEditorApi>(
      () => profileEditorApiModule.profileEditorApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i321.ProfilePhotosApi>(
      () => profilePhotosApiModule.profilePhotosApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i585.PublicProfileApi>(
      () => publicProfileApiModule.publicProfileApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i661.SessionsApi>(
      () => sessionsApiModule.sessionsApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i210.DataExportIdStore>(
      () => _i168.LocalDataExportIdStore(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i811.AccountRestrictionHolder>(
      () => _i82.InMemoryAccountRestrictionHolder(),
    );
    gh.lazySingleton<_i116.OpenAppSettingsUseCase>(
      () => _i116.OpenAppSettingsUseCase(gh<_i632.AppSettingsOpener>()),
    );
    gh.singleton<_i140.DataExportRemoteDataSource>(
      () => _i140.DataExportRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
        gh<_i27.DataExportApi>(),
      ),
    );
    gh.singleton<_i262.ProfileEditorRemoteDataSource>(
      () =>
          _i262.ProfileEditorRemoteDataSourceImpl(gh<_i554.ProfileEditorApi>()),
    );
    gh.singleton<_i418.AccountDeletionRemoteDataSource>(
      () => _i418.AccountDeletionRemoteDataSourceImpl(
        gh<_i477.AccountDeletionApi>(),
      ),
    );
    gh.singleton<_i794.CommercialRemoteDataSource>(
      () => _i794.CommercialRemoteDataSourceImpl(gh<_i105.CommercialApi>()),
    );
    gh.singleton<_i555.AccountDeletionRepository>(
      () => _i759.AccountDeletionRepositoryImpl(
        gh<_i418.AccountDeletionRemoteDataSource>(),
      ),
    );
    gh.singleton<_i279.SessionsRemoteDataSource>(
      () => _i279.SessionsRemoteDataSourceImpl(gh<_i661.SessionsApi>()),
    );
    gh.singleton<_i899.CommercialRepository>(
      () => _i819.CommercialRepositoryImpl(
        gh<_i794.CommercialRemoteDataSource>(),
      ),
    );
    gh.singleton<_i363.ProfileEditorRepository>(
      () => _i365.ProfileEditorRepositoryImpl(
        gh<_i262.ProfileEditorRemoteDataSource>(),
      ),
    );
    gh.singleton<_i1060.RequestsRemoteDataSource>(
      () => _i1060.RequestsRemoteDataSourceImpl(gh<_i867.RequestsApi>()),
    );
    gh.lazySingleton<_i705.LoadDeletionPreviewUseCase>(
      () => _i705.LoadDeletionPreviewUseCase(
        gh<_i555.AccountDeletionRepository>(),
      ),
    );
    gh.lazySingleton<_i981.SubmitAccountDeletionUseCase>(
      () => _i981.SubmitAccountDeletionUseCase(
        gh<_i555.AccountDeletionRepository>(),
      ),
    );
    gh.singleton<_i569.UserProfileRepository>(
      () => _i328.UserProfileRepositoryImpl(
        gh<_i694.UserProfileRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
      ),
    );
    gh.factory<_i922.UserProfileBloc>(
      () => _i922.UserProfileBloc(gh<_i494.GetAppInfoUseCase>()),
    );
    gh.singleton<_i248.PublicProfileRemoteDataSource>(
      () =>
          _i248.PublicProfileRemoteDataSourceImpl(gh<_i585.PublicProfileApi>()),
    );
    gh.singleton<_i210.DataExportRepository>(
      () => _i946.DataExportRepositoryImpl(
        gh<_i140.DataExportRemoteDataSource>(),
        gh<_i210.DataExportIdStore>(),
      ),
    );
    gh.lazySingleton<_i455.SaveProfileUseCase>(
      () => _i455.SaveProfileUseCase(
        gh<_i363.ProfileEditorRepository>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.singleton<_i372.ProfilePhotosRemoteDataSource>(
      () =>
          _i372.ProfilePhotosRemoteDataSourceImpl(gh<_i321.ProfilePhotosApi>()),
    );
    gh.singleton<_i270.OwnProfileRemoteDataSource>(
      () => _i270.OwnProfileRemoteDataSourceImpl(gh<_i529.OwnProfileApi>()),
    );
    gh.singleton<_i632.ProfilePhotosRepository>(
      () => _i99.ProfilePhotosRepositoryImpl(
        gh<_i372.ProfilePhotosRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i527.LogOutUseCase>(
      () => _i527.LogOutUseCase(
        gh<_i569.UserProfileRepository>(),
        gh<_i811.AccountRestrictionHolder>(),
        gh<_i811.SignOutHooks>(),
      ),
    );
    gh.singleton<_i295.PublicProfileRepository>(
      () => _i914.PublicProfileRepositoryImpl(
        gh<_i248.PublicProfileRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i419.GetPublicProfileUseCase>(
      () => _i419.GetPublicProfileUseCase(gh<_i295.PublicProfileRepository>()),
    );
    gh.singleton<_i351.RequestsRepository>(
      () => _i692.RequestsRepositoryImpl(gh<_i1060.RequestsRemoteDataSource>()),
    );
    gh.singleton<_i481.SessionsRepository>(
      () => _i814.SessionsRepositoryImpl(gh<_i279.SessionsRemoteDataSource>()),
    );
    gh.lazySingleton<_i318.DescribePhotoUseCase>(
      () => _i318.DescribePhotoUseCase(
        gh<_i632.ProfilePhotosRepository>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.lazySingleton<_i1013.RemovePhotoUseCase>(
      () => _i1013.RemovePhotoUseCase(
        gh<_i632.ProfilePhotosRepository>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.lazySingleton<_i150.RestorePhotoUseCase>(
      () => _i150.RestorePhotoUseCase(
        gh<_i632.ProfilePhotosRepository>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.lazySingleton<_i395.GetRequestDetailUseCase>(
      () => _i395.GetRequestDetailUseCase(gh<_i351.RequestsRepository>()),
    );
    gh.lazySingleton<_i1054.GetRequestSummaryUseCase>(
      () => _i1054.GetRequestSummaryUseCase(gh<_i351.RequestsRepository>()),
    );
    gh.lazySingleton<_i478.GetRequestsUseCase>(
      () => _i478.GetRequestsUseCase(gh<_i351.RequestsRepository>()),
    );
    gh.lazySingleton<_i725.SetCommercialStatusUseCase>(
      () => _i725.SetCommercialStatusUseCase(
        gh<_i899.CommercialRepository>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.factoryParam<_i690.DeleteAccountBloc, _i450.DeletionReason, dynamic>(
      (
        reason,
        _,
      ) => _i690.DeleteAccountBloc(
        reason,
        gh<_i705.LoadDeletionPreviewUseCase>(),
        gh<_i981.SubmitAccountDeletionUseCase>(),
      ),
    );
    gh.lazySingleton<_i225.GetCurrentUserUseCase>(
      () => _i225.GetCurrentUserUseCase(
        gh<_i569.UserProfileRepository>(),
        gh<_i811.AccountRestrictionHolder>(),
      ),
    );
    gh.lazySingleton<_i802.OpenDataExportUseCase>(
      () => _i802.OpenDataExportUseCase(
        gh<_i210.DataExportRepository>(),
        gh<_i210.DataExportLauncher>(),
      ),
    );
    gh.factory<_i627.CommercialBloc>(
      () => _i627.CommercialBloc(gh<_i725.SetCommercialStatusUseCase>()),
    );
    gh.lazySingleton<_i263.LoadDataExportUseCase>(
      () => _i263.LoadDataExportUseCase(gh<_i210.DataExportRepository>()),
    );
    gh.lazySingleton<_i343.RequestDataExportUseCase>(
      () => _i343.RequestDataExportUseCase(gh<_i210.DataExportRepository>()),
    );
    gh.lazySingleton<_i336.LoadProfileEditorUseCase>(
      () => _i336.LoadProfileEditorUseCase(
        gh<_i363.ProfileEditorRepository>(),
        gh<_i811.CatalogRepository>(),
      ),
    );
    gh.factory<_i273.MyRequestsBloc>(
      () => _i273.MyRequestsBloc(gh<_i478.GetRequestsUseCase>()),
    );
    gh.lazySingleton<_i100.UserBloc>(
      () => _i100.UserBloc(
        gh<_i225.GetCurrentUserUseCase>(),
        gh<_i527.LogOutUseCase>(),
      ),
      dispose: _i100.disposeUserBloc,
    );
    gh.factoryParam<_i364.RequestDetailBloc, String, dynamic>(
      (
        requestId,
        _,
      ) => _i364.RequestDetailBloc(
        requestId,
        gh<_i395.GetRequestDetailUseCase>(),
      ),
    );
    gh.factory<_i1011.RequestsSummaryBloc>(
      () => _i1011.RequestsSummaryBloc(gh<_i1054.GetRequestSummaryUseCase>()),
    );
    gh.lazySingleton<_i691.ChangePhotoUseCase>(
      () => _i691.ChangePhotoUseCase(
        gh<_i632.PhotoSelector>(),
        gh<_i632.ProfilePhotosRepository>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.factory<_i74.DataExportBloc>(
      () => _i74.DataExportBloc(
        gh<_i263.LoadDataExportUseCase>(),
        gh<_i343.RequestDataExportUseCase>(),
        gh<_i802.OpenDataExportUseCase>(),
      ),
    );
    gh.singleton<_i525.OwnProfileRepository>(
      () => _i1056.OwnProfileRepositoryImpl(
        gh<_i270.OwnProfileRemoteDataSource>(),
      ),
    );
    gh.factory<_i47.ProfileEditorBloc>(
      () => _i47.ProfileEditorBloc(
        gh<_i336.LoadProfileEditorUseCase>(),
        gh<_i455.SaveProfileUseCase>(),
      ),
    );
    gh.factoryParam<_i176.PublicProfileBloc, String, dynamic>(
      (
        userId,
        _,
      ) => _i176.PublicProfileBloc(
        userId,
        gh<_i419.GetPublicProfileUseCase>(),
      ),
    );
    gh.lazySingleton<_i67.DataExportDownloader>(
      () =>
          _i352.UseCaseDataExportDownloader(gh<_i802.OpenDataExportUseCase>()),
    );
    gh.factory<_i29.ProfilePhotosBloc>(
      () => _i29.ProfilePhotosBloc(
        gh<_i691.ChangePhotoUseCase>(),
        gh<_i318.DescribePhotoUseCase>(),
        gh<_i1013.RemovePhotoUseCase>(),
        gh<_i150.RestorePhotoUseCase>(),
        gh<_i116.OpenAppSettingsUseCase>(),
      ),
    );
    gh.lazySingleton<_i956.GetSessionsUseCase>(
      () => _i956.GetSessionsUseCase(gh<_i481.SessionsRepository>()),
    );
    gh.lazySingleton<_i764.RevokeSessionUseCase>(
      () => _i764.RevokeSessionUseCase(gh<_i481.SessionsRepository>()),
    );
    gh.lazySingleton<_i685.RevokeOtherSessionsUseCase>(
      () => _i685.RevokeOtherSessionsUseCase(gh<_i764.RevokeSessionUseCase>()),
    );
    gh.factory<_i186.SessionsBloc>(
      () => _i186.SessionsBloc(
        gh<_i956.GetSessionsUseCase>(),
        gh<_i764.RevokeSessionUseCase>(),
        gh<_i685.RevokeOtherSessionsUseCase>(),
      ),
    );
    gh.lazySingleton<_i897.GetOwnProfileUseCase>(
      () => _i897.GetOwnProfileUseCase(gh<_i525.OwnProfileRepository>()),
    );
    gh.lazySingleton<_i776.DownloadRequestExportUseCase>(
      () => _i776.DownloadRequestExportUseCase(gh<_i67.DataExportDownloader>()),
    );
    gh.factory<_i211.RequestActionBloc>(
      () => _i211.RequestActionBloc(
        gh<_i1062.CancelRequestUseCase>(),
        gh<_i776.DownloadRequestExportUseCase>(),
      ),
    );
    gh.factory<_i707.OwnProfileBloc>(
      () => _i707.OwnProfileBloc(
        gh<_i897.GetOwnProfileUseCase>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
  }
}

class _$SignOutHooksModule extends _i347.SignOutHooksModule {}

class _$CommercialApiModule extends _i539.CommercialApiModule {}

class _$DataExportApiModule extends _i789.DataExportApiModule {}

class _$AccountDeletionApiModule extends _i426.AccountDeletionApiModule {}

class _$RequestsApiModule extends _i611.RequestsApiModule {}

class _$OwnProfileApiModule extends _i215.OwnProfileApiModule {}

class _$ProfileEditorApiModule extends _i849.ProfileEditorApiModule {}

class _$ProfilePhotosApiModule extends _i549.ProfilePhotosApiModule {}

class _$PublicProfileApiModule extends _i1003.PublicProfileApiModule {}

class _$SessionsApiModule extends _i697.SessionsApiModule {}
