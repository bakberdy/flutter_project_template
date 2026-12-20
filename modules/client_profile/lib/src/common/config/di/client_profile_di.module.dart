// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_profile/src/common/config/di/sample_calls_module.dart'
    as _i11;
import 'package:client_profile/src/common/data/sample/sample_account_state.dart'
    as _i65;
import 'package:client_profile/src/common/data/sample/sample_avatar_files.dart'
    as _i632;
import 'package:client_profile/src/common/data/services/device_local_account_data.dart'
    as _i702;
import 'package:client_profile/src/common/data/services/env_support_contact_source.dart'
    as _i176;
import 'package:client_profile/src/common/data/services/local_data_export_id_store.dart'
    as _i324;
import 'package:client_profile/src/common/data/services/url_launcher_external_link_launcher.dart'
    as _i948;
import 'package:client_profile/src/common/domain/data_export_id_store.dart'
    as _i529;
import 'package:client_profile/src/common/domain/external_link_launcher.dart'
    as _i953;
import 'package:client_profile/src/common/domain/local_account_data.dart'
    as _i848;
import 'package:client_profile/src/common/domain/own_profile_changes.dart'
    as _i122;
import 'package:client_profile/src/common/domain/support_contact.dart' as _i51;
import 'package:client_profile/src/features/account_status/data/storage/in_memory_account_restriction_holder.dart'
    as _i82;
import 'package:client_profile/src/features/account_status/domain/usecases/get_support_contact_use_case.dart'
    as _i470;
import 'package:client_profile/src/features/account_status/domain/usecases/open_support_contact_use_case.dart'
    as _i1059;
import 'package:client_profile/src/features/account_status/presentation/blocs/support_contact/support_contact_cubit.dart'
    as _i374;
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart'
    as _i140;
import 'package:client_profile/src/features/data_export/data/datasources/sample_data_export_remote_data_source.dart'
    as _i107;
import 'package:client_profile/src/features/data_export/data/repositories/data_export_repository_impl.dart'
    as _i946;
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart'
    as _i210;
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
import 'package:client_profile/src/features/delete_account/data/datasources/sample_account_deletion_remote_data_source.dart'
    as _i525;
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
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart'
    as _i270;
import 'package:client_profile/src/features/own_profile/data/datasources/sample_own_profile_remote_data_source.dart'
    as _i903;
import 'package:client_profile/src/features/own_profile/data/repositories/own_profile_repository_impl.dart'
    as _i1056;
import 'package:client_profile/src/features/own_profile/domain/repositories/own_profile_repository.dart'
    as _i527;
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart'
    as _i897;
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart'
    as _i707;
import 'package:client_profile/src/features/profile/data/datasources/sample_user_profile_remote_data_source.dart'
    as _i103;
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
    as _i528;
import 'package:client_profile/src/features/profile/presentation/blocs/user/user_bloc.dart'
    as _i100;
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile/user_profile_bloc.dart'
    as _i922;
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart'
    as _i262;
import 'package:client_profile/src/features/profile_editor/data/datasources/sample_profile_editor_remote_data_source.dart'
    as _i266;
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
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart'
    as _i372;
import 'package:client_profile/src/features/profile_photos/data/datasources/sample_profile_photos_remote_data_source.dart'
    as _i740;
import 'package:client_profile/src/features/profile_photos/data/repositories/profile_photos_repository_impl.dart'
    as _i99;
import 'package:client_profile/src/features/profile_photos/data/services/app_settings_opener_impl.dart'
    as _i124;
import 'package:client_profile/src/features/profile_photos/data/services/image_picker_photo_selector.dart'
    as _i503;
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart'
    as _i633;
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart'
    as _i691;
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart'
    as _i116;
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart'
    as _i1013;
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart'
    as _i29;
import 'package:client_profile/src/features/sessions/data/datasources/sample_sessions_remote_data_source.dart'
    as _i581;
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart'
    as _i279;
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
    final sampleCallsModule = _$SampleCallsModule();
    final signOutHooksModule = _$SignOutHooksModule();
    gh.singleton<_i494.SampleCalls>(() => sampleCallsModule.sampleCalls);
    gh.singleton<_i632.SampleAvatarFiles>(() => _i632.SampleAvatarFiles());
    gh.lazySingleton<_i122.OwnProfileChanges>(() => _i122.OwnProfileChanges());
    gh.lazySingleton<_i811.SignOutHooks>(
        () => signOutHooksModule.signOutHooks());
    gh.singleton<_i633.AppSettingsOpener>(
        () => const _i124.AppSettingsOpenerImpl());
    gh.singleton<_i633.PhotoSelector>(
        () => const _i503.ImagePickerPhotoSelector());
    gh.singleton<_i529.DataExportIdStore>(
        () => _i324.LocalDataExportIdStore(gh<_i494.LocalStorage>()));
    gh.singleton<_i953.ExternalLinkLauncher>(
        () => const _i948.UrlLauncherExternalLinkLauncher());
    gh.singleton<_i51.SupportContactSource>(
        () => const _i176.EnvSupportContactSource());
    gh.singleton<_i811.AccountRestrictionHolder>(
        () => _i82.InMemoryAccountRestrictionHolder());
    gh.singleton<_i848.LocalAccountData>(() => _i702.DeviceLocalAccountData(
          gh<_i494.TokenStorage>(),
          gh<_i811.AccountRestrictionHolder>(),
          gh<_i529.DataExportIdStore>(),
        ));
    gh.lazySingleton<_i116.OpenAppSettingsUseCase>(
        () => _i116.OpenAppSettingsUseCase(gh<_i633.AppSettingsOpener>()));
    gh.lazySingleton<_i1059.OpenSupportContactUseCase>(
        () => _i1059.OpenSupportContactUseCase(
              gh<_i51.SupportContactSource>(),
              gh<_i953.ExternalLinkLauncher>(),
            ));
    gh.lazySingleton<_i470.GetSupportContactUseCase>(
        () => _i470.GetSupportContactUseCase(gh<_i51.SupportContactSource>()));
    gh.factory<_i922.UserProfileBloc>(
        () => _i922.UserProfileBloc(gh<_i811.GetAppInfoUseCase>()));
    gh.singleton<_i65.SampleAccountState>(
        () => _i65.SampleAccountState(gh<_i494.SampleWorld>()));
    gh.singleton<_i372.ProfilePhotosRemoteDataSource>(
        () => _i740.SampleProfilePhotosRemoteDataSource(
              gh<_i65.SampleAccountState>(),
              gh<_i632.SampleAvatarFiles>(),
              gh<_i494.SampleCalls>(),
            ));
    gh.singleton<_i140.DataExportRemoteDataSource>(
        () => _i107.SampleDataExportRemoteDataSource(
              gh<_i65.SampleAccountState>(),
              gh<_i494.SampleCalls>(),
            ));
    gh.singleton<_i270.OwnProfileRemoteDataSource>(
        () => _i903.SampleOwnProfileRemoteDataSource(
              gh<_i65.SampleAccountState>(),
              gh<_i494.SampleCalls>(),
            ));
    gh.singleton<_i633.ProfilePhotosRepository>(() =>
        _i99.ProfilePhotosRepositoryImpl(
            gh<_i372.ProfilePhotosRemoteDataSource>()));
    gh.singleton<_i262.ProfileEditorRemoteDataSource>(
        () => _i266.SampleProfileEditorRemoteDataSource(
              gh<_i65.SampleAccountState>(),
              gh<_i494.SampleCalls>(),
            ));
    gh.singleton<_i694.UserProfileRemoteDataSource>(
        () => _i103.SampleUserProfileRemoteDataSource(
              gh<_i65.SampleAccountState>(),
              gh<_i494.SampleCalls>(),
            ));
    gh.singleton<_i418.AccountDeletionRemoteDataSource>(
        () => _i525.SampleAccountDeletionRemoteDataSource(
              gh<_i65.SampleAccountState>(),
              gh<_i632.SampleAvatarFiles>(),
              gh<_i494.SampleCalls>(),
            ));
    gh.singleton<_i279.SessionsRemoteDataSource>(
        () => _i581.SampleSessionsRemoteDataSource(
              gh<_i65.SampleAccountState>(),
              gh<_i494.SampleCalls>(),
            ));
    gh.factory<_i374.SupportContactCubit>(() => _i374.SupportContactCubit(
          gh<_i470.GetSupportContactUseCase>(),
          gh<_i1059.OpenSupportContactUseCase>(),
        ));
    gh.singleton<_i481.SessionsRepository>(() =>
        _i814.SessionsRepositoryImpl(gh<_i279.SessionsRemoteDataSource>()));
    gh.lazySingleton<_i1013.RemovePhotoUseCase>(() => _i1013.RemovePhotoUseCase(
          gh<_i633.ProfilePhotosRepository>(),
          gh<_i122.OwnProfileChanges>(),
        ));
    gh.singleton<_i555.AccountDeletionRepository>(() =>
        _i759.AccountDeletionRepositoryImpl(
            gh<_i418.AccountDeletionRemoteDataSource>()));
    gh.singleton<_i363.ProfileEditorRepository>(() =>
        _i365.ProfileEditorRepositoryImpl(
            gh<_i262.ProfileEditorRemoteDataSource>()));
    gh.lazySingleton<_i705.LoadDeletionPreviewUseCase>(() =>
        _i705.LoadDeletionPreviewUseCase(
            gh<_i555.AccountDeletionRepository>()));
    gh.singleton<_i569.UserProfileRepository>(
        () => _i328.UserProfileRepositoryImpl(
              gh<_i694.UserProfileRemoteDataSource>(),
              gh<_i494.TokenStorage>(),
            ));
    gh.lazySingleton<_i455.SaveProfileUseCase>(() => _i455.SaveProfileUseCase(
          gh<_i363.ProfileEditorRepository>(),
          gh<_i122.OwnProfileChanges>(),
        ));
    gh.singleton<_i210.DataExportRepository>(
        () => _i946.DataExportRepositoryImpl(
              gh<_i140.DataExportRemoteDataSource>(),
              gh<_i529.DataExportIdStore>(),
            ));
    gh.lazySingleton<_i802.OpenDataExportUseCase>(
        () => _i802.OpenDataExportUseCase(
              gh<_i210.DataExportRepository>(),
              gh<_i953.ExternalLinkLauncher>(),
            ));
    gh.lazySingleton<_i691.ChangePhotoUseCase>(() => _i691.ChangePhotoUseCase(
          gh<_i633.PhotoSelector>(),
          gh<_i633.ProfilePhotosRepository>(),
          gh<_i122.OwnProfileChanges>(),
        ));
    gh.lazySingleton<_i336.LoadProfileEditorUseCase>(() =>
        _i336.LoadProfileEditorUseCase(gh<_i363.ProfileEditorRepository>()));
    gh.singleton<_i527.OwnProfileRepository>(() =>
        _i1056.OwnProfileRepositoryImpl(
            gh<_i270.OwnProfileRemoteDataSource>()));
    gh.lazySingleton<_i981.SubmitAccountDeletionUseCase>(
        () => _i981.SubmitAccountDeletionUseCase(
              gh<_i555.AccountDeletionRepository>(),
              gh<_i848.LocalAccountData>(),
              gh<_i811.SignOutHooks>(),
            ));
    gh.factory<_i47.ProfileEditorBloc>(() => _i47.ProfileEditorBloc(
          gh<_i336.LoadProfileEditorUseCase>(),
          gh<_i455.SaveProfileUseCase>(),
        ));
    gh.lazySingleton<_i528.LogOutUseCase>(() => _i528.LogOutUseCase(
          gh<_i569.UserProfileRepository>(),
          gh<_i811.AccountRestrictionHolder>(),
          gh<_i811.SignOutHooks>(),
        ));
    gh.lazySingleton<_i956.GetSessionsUseCase>(
        () => _i956.GetSessionsUseCase(gh<_i481.SessionsRepository>()));
    gh.lazySingleton<_i764.RevokeSessionUseCase>(
        () => _i764.RevokeSessionUseCase(gh<_i481.SessionsRepository>()));
    gh.lazySingleton<_i685.RevokeOtherSessionsUseCase>(() =>
        _i685.RevokeOtherSessionsUseCase(gh<_i764.RevokeSessionUseCase>()));
    gh.factoryParam<_i690.DeleteAccountBloc, _i450.DeletionReason, dynamic>((
      reason,
      _,
    ) =>
        _i690.DeleteAccountBloc(
          reason,
          gh<_i705.LoadDeletionPreviewUseCase>(),
          gh<_i981.SubmitAccountDeletionUseCase>(),
        ));
    gh.lazySingleton<_i225.GetCurrentUserUseCase>(
        () => _i225.GetCurrentUserUseCase(
              gh<_i569.UserProfileRepository>(),
              gh<_i811.AccountRestrictionHolder>(),
            ));
    gh.factory<_i186.SessionsBloc>(() => _i186.SessionsBloc(
          gh<_i956.GetSessionsUseCase>(),
          gh<_i764.RevokeSessionUseCase>(),
          gh<_i685.RevokeOtherSessionsUseCase>(),
        ));
    gh.lazySingleton<_i263.LoadDataExportUseCase>(
        () => _i263.LoadDataExportUseCase(gh<_i210.DataExportRepository>()));
    gh.lazySingleton<_i343.RequestDataExportUseCase>(
        () => _i343.RequestDataExportUseCase(gh<_i210.DataExportRepository>()));
    gh.factory<_i29.ProfilePhotosBloc>(() => _i29.ProfilePhotosBloc(
          gh<_i691.ChangePhotoUseCase>(),
          gh<_i1013.RemovePhotoUseCase>(),
          gh<_i116.OpenAppSettingsUseCase>(),
        ));
    gh.lazySingleton<_i100.UserBloc>(
      () => _i100.UserBloc(
        gh<_i225.GetCurrentUserUseCase>(),
        gh<_i528.LogOutUseCase>(),
      ),
      dispose: _i100.disposeUserBloc,
    );
    gh.lazySingleton<_i897.GetOwnProfileUseCase>(
        () => _i897.GetOwnProfileUseCase(gh<_i527.OwnProfileRepository>()));
    gh.factory<_i74.DataExportBloc>(() => _i74.DataExportBloc(
          gh<_i263.LoadDataExportUseCase>(),
          gh<_i343.RequestDataExportUseCase>(),
          gh<_i802.OpenDataExportUseCase>(),
        ));
    gh.factory<_i707.OwnProfileBloc>(() => _i707.OwnProfileBloc(
          gh<_i897.GetOwnProfileUseCase>(),
          gh<_i122.OwnProfileChanges>(),
        ));
  }
}

class _$SampleCallsModule extends _i11.SampleCallsModule {}

class _$SignOutHooksModule extends _i347.SignOutHooksModule {}
