// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_profile/src/common/data/datasources/user_profile_remote_data_source.dart'
    as _i126;
import 'package:client_profile/src/common/data/repositories/device_local_account_data_repository.dart'
    as _i67;
import 'package:client_profile/src/common/data/repositories/env_support_contact_repository.dart'
    as _i58;
import 'package:client_profile/src/common/data/repositories/local_data_export_id_repository.dart'
    as _i230;
import 'package:client_profile/src/common/data/repositories/url_launcher_external_link_repository.dart'
    as _i475;
import 'package:client_profile/src/common/data/repositories/user_profile_repository_impl.dart'
    as _i948;
import 'package:client_profile/src/common/domain/own_profile_changes.dart'
    as _i122;
import 'package:client_profile/src/common/domain/repositories/data_export_id_repository.dart'
    as _i231;
import 'package:client_profile/src/common/domain/repositories/external_link_repository.dart'
    as _i758;
import 'package:client_profile/src/common/domain/repositories/local_account_data_repository.dart'
    as _i79;
import 'package:client_profile/src/common/domain/repositories/support_contact_repository.dart'
    as _i659;
import 'package:client_profile/src/common/domain/repositories/user_profile_repository.dart'
    as _i579;
import 'package:client_profile/src/features/account_status/data/repositories/in_memory_account_restriction_repository.dart'
    as _i466;
import 'package:client_profile/src/features/current_user/data/readers/holder_current_user_reader.dart'
    as _i507;
import 'package:client_profile/src/features/current_user/data/repositories/in_memory_current_user_repository.dart'
    as _i399;
import 'package:client_profile/src/features/current_user/domain/current_user_domain.dart'
    as _i824;
import 'package:client_profile/src/features/current_user/domain/repositories/current_user_repository.dart'
    as _i685;
import 'package:client_profile/src/features/current_user/domain/usecases/clear_current_user_use_case.dart'
    as _i922;
import 'package:client_profile/src/features/current_user/domain/usecases/get_current_user_use_case.dart'
    as _i694;
import 'package:client_profile/src/features/current_user/domain/usecases/refresh_current_user_use_case.dart'
    as _i10;
import 'package:client_profile/src/features/current_user/domain/usecases/watch_current_user_use_case.dart'
    as _i393;
import 'package:client_profile/src/features/current_user/presentation/blocs/current_user/current_user_bloc.dart'
    as _i907;
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart'
    as _i140;
import 'package:client_profile/src/features/data_export/data/repositories/data_export_repository_impl.dart'
    as _i946;
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart'
    as _i210;
import 'package:client_profile/src/features/data_export/domain/usecases/can_request_data_export_use_case.dart'
    as _i689;
import 'package:client_profile/src/features/data_export/domain/usecases/download_data_export_use_case.dart'
    as _i287;
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart'
    as _i263;
import 'package:client_profile/src/features/data_export/domain/usecases/open_data_export_use_case.dart'
    as _i802;
import 'package:client_profile/src/features/data_export/domain/usecases/request_data_export_use_case.dart'
    as _i343;
import 'package:client_profile/src/features/data_export/presentation/blocs/data_export/data_export_bloc.dart'
    as _i74;
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart'
    as _i418;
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
import 'package:client_profile/src/features/log_out/domain/usecases/log_out_use_case.dart'
    as _i63;
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart'
    as _i270;
import 'package:client_profile/src/features/own_profile/data/repositories/own_profile_repository_impl.dart'
    as _i1056;
import 'package:client_profile/src/features/own_profile/domain/repositories/own_profile_repository.dart'
    as _i525;
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart'
    as _i897;
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart'
    as _i707;
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart'
    as _i262;
import 'package:client_profile/src/features/profile_editor/data/repositories/profile_editor_repository_impl.dart'
    as _i365;
import 'package:client_profile/src/features/profile_editor/domain/repositories/profile_editor_repository.dart'
    as _i363;
import 'package:client_profile/src/features/profile_editor/domain/usecases/load_profile_editor_use_case.dart'
    as _i336;
import 'package:client_profile/src/features/profile_editor/domain/usecases/save_profile_use_case.dart'
    as _i455;
import 'package:client_profile/src/features/profile_editor/domain/usecases/update_profile_draft_use_case.dart'
    as _i346;
import 'package:client_profile/src/features/profile_editor/presentation/blocs/profile_editor/profile_editor_bloc.dart'
    as _i47;
import 'package:client_profile/src/features/profile_photos/data/datasources/app_settings_data_source.dart'
    as _i630;
import 'package:client_profile/src/features/profile_photos/data/datasources/photo_picker_data_source.dart'
    as _i253;
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart'
    as _i372;
import 'package:client_profile/src/features/profile_photos/data/repositories/app_settings_repository_impl.dart'
    as _i467;
import 'package:client_profile/src/features/profile_photos/data/repositories/photo_selection_repository_impl.dart'
    as _i578;
import 'package:client_profile/src/features/profile_photos/data/repositories/profile_photos_repository_impl.dart'
    as _i99;
import 'package:client_profile/src/features/profile_photos/domain/repositories/app_settings_repository.dart'
    as _i124;
import 'package:client_profile/src/features/profile_photos/domain/repositories/photo_selection_repository.dart'
    as _i931;
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart'
    as _i632;
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart'
    as _i691;
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart'
    as _i116;
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart'
    as _i1013;
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart'
    as _i29;
import 'package:client_profile/src/features/profile_tab/domain/usecases/get_app_build_details_use_case.dart'
    as _i27;
import 'package:client_profile/src/features/profile_tab/presentation/blocs/user_profile/user_profile_bloc.dart'
    as _i505;
import 'package:client_profile/src/features/session/data/repositories/in_memory_session_repository.dart'
    as _i330;
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart'
    as _i353;
import 'package:client_profile/src/features/session/domain/usecases/acknowledge_session_notice_use_case.dart'
    as _i912;
import 'package:client_profile/src/features/session/domain/usecases/answer_session_prompt_use_case.dart'
    as _i704;
import 'package:client_profile/src/features/session/domain/usecases/change_session_user_use_case.dart'
    as _i155;
import 'package:client_profile/src/features/session/domain/usecases/close_session_flow_use_case.dart'
    as _i853;
import 'package:client_profile/src/features/session/domain/usecases/end_sign_in_push_use_case.dart'
    as _i317;
import 'package:client_profile/src/features/session/domain/usecases/report_account_state_use_case.dart'
    as _i1007;
import 'package:client_profile/src/features/session/domain/usecases/report_session_ended_use_case.dart'
    as _i960;
import 'package:client_profile/src/features/session/domain/usecases/request_account_deletion_use_case.dart'
    as _i527;
import 'package:client_profile/src/features/session/domain/usecases/start_session_use_case.dart'
    as _i748;
import 'package:client_profile/src/features/session/domain/usecases/watch_session_phase_use_case.dart'
    as _i1011;
import 'package:client_profile/src/features/session/presentation/blocs/session/session_bloc.dart'
    as _i52;
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart'
    as _i279;
import 'package:client_profile/src/features/sessions/data/repositories/sessions_repository_impl.dart'
    as _i814;
import 'package:client_profile/src/features/sessions/domain/repositories/sessions_repository.dart'
    as _i481;
import 'package:client_profile/src/features/sessions/domain/usecases/get_sessions_use_case.dart'
    as _i956;
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_other_sessions_use_case.dart'
    as _i686;
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_session_use_case.dart'
    as _i764;
import 'package:client_profile/src/features/sessions/presentation/blocs/sessions/sessions_bloc.dart'
    as _i186;
import 'package:client_profile/src/features/support_contact/domain/usecases/get_support_contact_use_case.dart'
    as _i644;
import 'package:client_profile/src/features/support_contact/domain/usecases/open_support_contact_use_case.dart'
    as _i996;
import 'package:client_profile/src/features/support_contact/presentation/blocs/support_contact/support_contact_bloc.dart'
    as _i1024;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientProfilePackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i630.AppSettingsDataSource>(
      () => const _i630.AppSettingsDataSource(),
    );
    gh.singleton<_i253.PhotoPickerDataSource>(
      () => const _i253.PhotoPickerDataSource(),
    );
    gh.lazySingleton<_i122.OwnProfileChanges>(() => _i122.OwnProfileChanges());
    gh.lazySingleton<_i689.CanRequestDataExportUseCase>(
      () => _i689.CanRequestDataExportUseCase(),
    );
    gh.lazySingleton<_i346.UpdateProfileDraftUseCase>(
      () => const _i346.UpdateProfileDraftUseCase(),
    );
    gh.singleton<_i525.OwnProfileRepository>(
      () => _i1056.OwnProfileRepositoryImpl(
        gh<_i270.OwnProfileRemoteDataSource>(),
      ),
    );
    gh.singleton<_i758.ExternalLinkRepository>(
      () => const _i475.UrlLauncherExternalLinkRepository(),
    );
    gh.singleton<_i231.DataExportIdRepository>(
      () => _i230.LocalDataExportIdRepository(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i27.GetAppBuildDetailsUseCase>(
      () => _i27.GetAppBuildDetailsUseCase(gh<_i811.GetAppInfoUseCase>()),
    );
    gh.singleton<_i632.ProfilePhotosRepository>(
      () => _i99.ProfilePhotosRepositoryImpl(
        gh<_i372.ProfilePhotosRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i685.CurrentUserRepository>(
      () => _i399.InMemoryCurrentUserRepository(),
      dispose: (i) => i.dispose(),
    );
    gh.singleton<_i811.AccountRestrictionRepository>(
      () => _i466.InMemoryAccountRestrictionRepository(),
    );
    gh.singleton<_i659.SupportContactRepository>(
      () => const _i58.EnvSupportContactRepository(),
    );
    gh.singleton<_i579.UserProfileRepository>(
      () => _i948.UserProfileRepositoryImpl(
        gh<_i126.UserProfileRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
      ),
    );
    gh.lazySingleton<_i644.GetSupportContactUseCase>(
      () =>
          _i644.GetSupportContactUseCase(gh<_i659.SupportContactRepository>()),
    );
    gh.lazySingleton<_i996.OpenSupportContactUseCase>(
      () => _i996.OpenSupportContactUseCase(
        gh<_i659.SupportContactRepository>(),
        gh<_i758.ExternalLinkRepository>(),
      ),
    );
    gh.singleton<_i124.AppSettingsRepository>(
      () => _i467.AppSettingsRepositoryImpl(gh<_i630.AppSettingsDataSource>()),
    );
    gh.singleton<_i481.SessionsRepository>(
      () => _i814.SessionsRepositoryImpl(gh<_i279.SessionsRemoteDataSource>()),
    );
    gh.lazySingleton<_i1013.RemovePhotoUseCase>(
      () => _i1013.RemovePhotoUseCase(
        gh<_i632.ProfilePhotosRepository>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.lazySingleton<_i353.SessionRepository>(
      () => _i330.InMemorySessionRepository(gh<_i494.TokenStorage>()),
    );
    gh.factory<_i505.UserProfileBloc>(
      () => _i505.UserProfileBloc(gh<_i27.GetAppBuildDetailsUseCase>()),
    );
    gh.singleton<_i555.AccountDeletionRepository>(
      () => _i759.AccountDeletionRepositoryImpl(
        gh<_i418.AccountDeletionRemoteDataSource>(),
      ),
    );
    gh.singleton<_i363.ProfileEditorRepository>(
      () => _i365.ProfileEditorRepositoryImpl(
        gh<_i262.ProfileEditorRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i912.AcknowledgeSessionNoticeUseCase>(
      () =>
          _i912.AcknowledgeSessionNoticeUseCase(gh<_i353.SessionRepository>()),
    );
    gh.lazySingleton<_i704.AnswerSessionPromptUseCase>(
      () => _i704.AnswerSessionPromptUseCase(gh<_i353.SessionRepository>()),
    );
    gh.lazySingleton<_i155.ChangeSessionUserUseCase>(
      () => _i155.ChangeSessionUserUseCase(gh<_i353.SessionRepository>()),
    );
    gh.lazySingleton<_i853.CloseSessionFlowUseCase>(
      () => _i853.CloseSessionFlowUseCase(gh<_i353.SessionRepository>()),
    );
    gh.lazySingleton<_i317.EndSignInPushUseCase>(
      () => _i317.EndSignInPushUseCase(gh<_i353.SessionRepository>()),
    );
    gh.lazySingleton<_i527.RequestAccountDeletionUseCase>(
      () => _i527.RequestAccountDeletionUseCase(gh<_i353.SessionRepository>()),
    );
    gh.lazySingleton<_i748.StartSessionUseCase>(
      () => _i748.StartSessionUseCase(gh<_i353.SessionRepository>()),
    );
    gh.lazySingleton<_i1011.WatchSessionPhaseUseCase>(
      () => _i1011.WatchSessionPhaseUseCase(gh<_i353.SessionRepository>()),
    );
    gh.singleton<_i79.LocalAccountDataRepository>(
      () => _i67.DeviceLocalAccountDataRepository(
        gh<_i494.TokenStorage>(),
        gh<_i811.AccountRestrictionRepository>(),
        gh<_i231.DataExportIdRepository>(),
      ),
    );
    gh.lazySingleton<_i705.LoadDeletionPreviewUseCase>(
      () => _i705.LoadDeletionPreviewUseCase(
        gh<_i555.AccountDeletionRepository>(),
      ),
    );
    gh.lazySingleton<_i897.GetOwnProfileUseCase>(
      () => _i897.GetOwnProfileUseCase(gh<_i525.OwnProfileRepository>()),
    );
    gh.singleton<_i210.DataExportRepository>(
      () => _i946.DataExportRepositoryImpl(
        gh<_i140.DataExportRemoteDataSource>(),
        gh<_i231.DataExportIdRepository>(),
      ),
    );
    gh.lazySingleton<_i116.OpenAppSettingsUseCase>(
      () => _i116.OpenAppSettingsUseCase(gh<_i124.AppSettingsRepository>()),
    );
    gh.lazySingleton<_i802.OpenDataExportUseCase>(
      () => _i802.OpenDataExportUseCase(
        gh<_i210.DataExportRepository>(),
        gh<_i758.ExternalLinkRepository>(),
      ),
    );
    gh.singleton<_i931.PhotoSelectionRepository>(
      () =>
          _i578.PhotoSelectionRepositoryImpl(gh<_i253.PhotoPickerDataSource>()),
    );
    gh.lazySingleton<_i455.SaveProfileUseCase>(
      () => _i455.SaveProfileUseCase(
        gh<_i363.ProfileEditorRepository>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.lazySingleton<_i336.LoadProfileEditorUseCase>(
      () => _i336.LoadProfileEditorUseCase(gh<_i363.ProfileEditorRepository>()),
    );
    gh.lazySingleton<_i393.WatchCurrentUserUseCase>(
      () => _i393.WatchCurrentUserUseCase(gh<_i685.CurrentUserRepository>()),
    );
    gh.lazySingleton<_i1007.ReportAccountStateUseCase>(
      () => _i1007.ReportAccountStateUseCase(
        gh<_i353.SessionRepository>(),
        gh<_i811.AccountRestrictionRepository>(),
      ),
    );
    gh.lazySingleton<_i960.ReportSessionEndedUseCase>(
      () => _i960.ReportSessionEndedUseCase(
        gh<_i353.SessionRepository>(),
        gh<_i811.AccountRestrictionRepository>(),
      ),
    );
    gh.lazySingleton<_i811.CurrentUserReader>(
      () => _i507.HolderCurrentUserReader(gh<_i685.CurrentUserRepository>()),
    );
    gh.lazySingleton<_i694.GetCurrentUserUseCase>(
      () => _i694.GetCurrentUserUseCase(
        gh<_i579.UserProfileRepository>(),
        gh<_i811.AccountRestrictionRepository>(),
      ),
    );
    gh.lazySingleton<_i956.GetSessionsUseCase>(
      () => _i956.GetSessionsUseCase(gh<_i481.SessionsRepository>()),
    );
    gh.lazySingleton<_i764.RevokeSessionUseCase>(
      () => _i764.RevokeSessionUseCase(gh<_i481.SessionsRepository>()),
    );
    gh.factory<_i1024.SupportContactBloc>(
      () => _i1024.SupportContactBloc(
        gh<_i644.GetSupportContactUseCase>(),
        gh<_i996.OpenSupportContactUseCase>(),
      ),
    );
    gh.lazySingleton<_i686.RevokeOtherSessionsUseCase>(
      () => _i686.RevokeOtherSessionsUseCase(
        gh<_i764.RevokeSessionUseCase>(),
        gh<_i956.GetSessionsUseCase>(),
      ),
    );
    gh.factory<_i52.SessionBloc>(
      () => _i52.SessionBloc(
        gh<_i1011.WatchSessionPhaseUseCase>(),
        gh<_i960.ReportSessionEndedUseCase>(),
        gh<_i704.AnswerSessionPromptUseCase>(),
        gh<_i912.AcknowledgeSessionNoticeUseCase>(),
        gh<_i853.CloseSessionFlowUseCase>(),
        gh<_i317.EndSignInPushUseCase>(),
        gh<_i748.StartSessionUseCase>(),
        gh<_i155.ChangeSessionUserUseCase>(),
        gh<_i1007.ReportAccountStateUseCase>(),
        gh<_i527.RequestAccountDeletionUseCase>(),
      ),
    );
    gh.lazySingleton<_i691.ChangePhotoUseCase>(
      () => _i691.ChangePhotoUseCase(
        gh<_i931.PhotoSelectionRepository>(),
        gh<_i632.ProfilePhotosRepository>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.lazySingleton<_i981.SubmitAccountDeletionUseCase>(
      () => _i981.SubmitAccountDeletionUseCase(
        gh<_i555.AccountDeletionRepository>(),
        gh<_i79.LocalAccountDataRepository>(),
      ),
    );
    gh.factory<_i186.SessionsBloc>(
      () => _i186.SessionsBloc(
        gh<_i956.GetSessionsUseCase>(),
        gh<_i764.RevokeSessionUseCase>(),
        gh<_i686.RevokeOtherSessionsUseCase>(),
      ),
    );
    gh.factory<_i47.ProfileEditorBloc>(
      () => _i47.ProfileEditorBloc(
        gh<_i336.LoadProfileEditorUseCase>(),
        gh<_i455.SaveProfileUseCase>(),
        gh<_i346.UpdateProfileDraftUseCase>(),
      ),
    );
    gh.lazySingleton<_i263.LoadDataExportUseCase>(
      () => _i263.LoadDataExportUseCase(gh<_i210.DataExportRepository>()),
    );
    gh.lazySingleton<_i343.RequestDataExportUseCase>(
      () => _i343.RequestDataExportUseCase(gh<_i210.DataExportRepository>()),
    );
    gh.factory<_i29.ProfilePhotosBloc>(
      () => _i29.ProfilePhotosBloc(
        gh<_i691.ChangePhotoUseCase>(),
        gh<_i1013.RemovePhotoUseCase>(),
      ),
    );
    gh.factory<_i707.OwnProfileBloc>(
      () => _i707.OwnProfileBloc(
        gh<_i897.GetOwnProfileUseCase>(),
        gh<_i122.OwnProfileChanges>(),
      ),
    );
    gh.lazySingleton<_i10.RefreshCurrentUserUseCase>(
      () => _i10.RefreshCurrentUserUseCase(
        gh<_i694.GetCurrentUserUseCase>(),
        gh<_i685.CurrentUserRepository>(),
      ),
    );
    gh.lazySingleton<_i922.ClearCurrentUserUseCase>(
      () => _i922.ClearCurrentUserUseCase(
        gh<_i10.RefreshCurrentUserUseCase>(),
        gh<_i685.CurrentUserRepository>(),
      ),
    );
    gh.lazySingleton<_i287.DownloadDataExportUseCase>(
      () => _i287.DownloadDataExportUseCase(
        gh<_i802.OpenDataExportUseCase>(),
        gh<_i263.LoadDataExportUseCase>(),
      ),
    );
    gh.factory<_i74.DataExportBloc>(
      () => _i74.DataExportBloc(
        gh<_i263.LoadDataExportUseCase>(),
        gh<_i343.RequestDataExportUseCase>(),
        gh<_i287.DownloadDataExportUseCase>(),
        gh<_i689.CanRequestDataExportUseCase>(),
      ),
    );
    gh.factory<_i907.CurrentUserBloc>(
      () => _i907.CurrentUserBloc(
        gh<_i393.WatchCurrentUserUseCase>(),
        gh<_i10.RefreshCurrentUserUseCase>(),
      ),
    );
    gh.lazySingleton<_i63.LogOutUseCase>(
      () => _i63.LogOutUseCase(
        gh<_i579.UserProfileRepository>(),
        gh<_i811.AccountRestrictionRepository>(),
        gh<_i824.ClearCurrentUserUseCase>(),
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
  }
}
