// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart'
    as _i699;
import 'package:client_auth/src/common/data/repositories/legal_document_text_repository_impl.dart'
    as _i928;
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart'
    as _i749;
import 'package:client_auth/src/common/domain/usecases/load_legal_document_text_use_case.dart'
    as _i65;
import 'package:client_auth/src/common/presentation/blocs/legal_document_text_cubit.dart'
    as _i523;
import 'package:client_auth/src/features/app_update/data/api/app_config_api.dart'
    as _i542;
import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart'
    as _i392;
import 'package:client_auth/src/features/app_update/data/di/app_config_api_module.dart'
    as _i929;
import 'package:client_auth/src/features/app_update/data/repositories/app_config_repository_impl.dart'
    as _i755;
import 'package:client_auth/src/features/app_update/data/repositories/maintenance_repository_impl.dart'
    as _i540;
import 'package:client_auth/src/features/app_update/data/services/url_launcher_store_opener.dart'
    as _i387;
import 'package:client_auth/src/features/app_update/data/storage/local_app_update_dismissal_store.dart'
    as _i580;
import 'package:client_auth/src/features/app_update/data/storage/local_maintenance_dismissal_store.dart'
    as _i601;
import 'package:client_auth/src/features/app_update/domain/repositories/app_config_repository.dart'
    as _i75;
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_store.dart'
    as _i319;
import 'package:client_auth/src/features/app_update/domain/repositories/maintenance_repository.dart'
    as _i293;
import 'package:client_auth/src/features/app_update/domain/repositories/store_opener.dart'
    as _i482;
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_app_update_use_case.dart'
    as _i1071;
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_maintenance_banner_use_case.dart'
    as _i1057;
import 'package:client_auth/src/features/app_update/domain/usecases/load_app_update_use_case.dart'
    as _i1044;
import 'package:client_auth/src/features/app_update/domain/usecases/load_maintenance_use_case.dart'
    as _i766;
import 'package:client_auth/src/features/app_update/domain/usecases/open_store_use_case.dart'
    as _i664;
import 'package:client_auth/src/features/app_update/domain/usecases/resolve_outage_use_case.dart'
    as _i39;
import 'package:client_auth/src/features/app_update/presentation/blocs/app_update/app_update_bloc.dart'
    as _i986;
import 'package:client_auth/src/features/app_update/presentation/blocs/maintenance/maintenance_bloc.dart'
    as _i131;
import 'package:client_auth/src/features/auth/data/api/auth_api.dart' as _i498;
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart'
    as _i279;
import 'package:client_auth/src/features/auth/data/datasources/phone_verification_remote_data_source.dart'
    as _i644;
import 'package:client_auth/src/features/auth/data/di/auth_api_module.dart'
    as _i30;
import 'package:client_auth/src/features/auth/data/providers/google_client_ids.dart'
    as _i927;
import 'package:client_auth/src/features/auth/data/providers/google_sign_in_identity_provider.dart'
    as _i151;
import 'package:client_auth/src/features/auth/data/providers/sign_in_with_apple_identity_provider.dart'
    as _i123;
import 'package:client_auth/src/features/auth/data/repositories/auth_repository_impl.dart'
    as _i201;
import 'package:client_auth/src/features/auth/data/repositories/phone_verification_repository_impl.dart'
    as _i239;
import 'package:client_auth/src/features/auth/data/storage/in_memory_registration_token_holder.dart'
    as _i445;
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart'
    as _i637;
import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart'
    as _i869;
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart'
    as _i369;
import 'package:client_auth/src/features/auth/domain/providers/apple_identity_provider.dart'
    as _i585;
import 'package:client_auth/src/features/auth/domain/providers/google_identity_provider.dart'
    as _i509;
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart'
    as _i296;
import 'package:client_auth/src/features/auth/domain/repositories/phone_verification_repository.dart'
    as _i903;
import 'package:client_auth/src/features/auth/domain/usecases/confirm_account_link_use_case.dart'
    as _i261;
import 'package:client_auth/src/features/auth/domain/usecases/request_phone_verification_code_use_case.dart'
    as _i309;
import 'package:client_auth/src/features/auth/domain/usecases/request_sms_code_use_case.dart'
    as _i858;
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_apple_use_case.dart'
    as _i631;
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_google_use_case.dart'
    as _i773;
import 'package:client_auth/src/features/auth/domain/usecases/verify_phone_use_case.dart'
    as _i971;
import 'package:client_auth/src/features/auth/domain/usecases/verify_sms_code_use_case.dart'
    as _i1036;
import 'package:client_auth/src/features/auth/presentation/blocs/auth_code/auth_code_bloc.dart'
    as _i216;
import 'package:client_auth/src/features/auth/presentation/blocs/auth_phone/auth_phone_bloc.dart'
    as _i710;
import 'package:client_auth/src/features/auth/presentation/blocs/auth_provider/auth_provider_bloc.dart'
    as _i723;
import 'package:client_auth/src/features/auth/presentation/blocs/phone_verification_code/phone_verification_code_bloc.dart'
    as _i412;
import 'package:client_auth/src/features/auth/presentation/blocs/phone_verification_link/phone_verification_link_bloc.dart'
    as _i474;
import 'package:client_auth/src/features/auth/presentation/blocs/phone_verification_phone/phone_verification_phone_bloc.dart'
    as _i964;
import 'package:client_auth/src/features/pending_intent/data/services/save_pending_intent_writer.dart'
    as _i303;
import 'package:client_auth/src/features/pending_intent/data/storage/local_pending_intent_store.dart'
    as _i966;
import 'package:client_auth/src/features/pending_intent/domain/usecases/clear_pending_intent_use_case.dart'
    as _i162;
import 'package:client_auth/src/features/pending_intent/domain/usecases/resolve_pending_intent_use_case.dart'
    as _i806;
import 'package:client_auth/src/features/pending_intent/domain/usecases/save_pending_intent_use_case.dart'
    as _i517;
import 'package:client_auth/src/features/registration/data/api/registration_api.dart'
    as _i336;
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart'
    as _i124;
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart'
    as _i740;
import 'package:client_auth/src/features/registration/data/di/registration_api_module.dart'
    as _i603;
import 'package:client_auth/src/features/registration/data/repositories/legal_documents_repository_impl.dart'
    as _i320;
import 'package:client_auth/src/features/registration/data/repositories/registration_repository_impl.dart'
    as _i68;
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart'
    as _i413;
import 'package:client_auth/src/features/registration/domain/repositories/registration_repository.dart'
    as _i961;
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart'
    as _i165;
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart'
    as _i207;
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart'
    as _i262;
import 'package:client_auth/src/features/risk_acknowledgment/data/api/risk_acknowledgment_api.dart'
    as _i703;
import 'package:client_auth/src/features/risk_acknowledgment/data/datasources/risk_acknowledgment_remote_data_source.dart'
    as _i863;
import 'package:client_auth/src/features/risk_acknowledgment/data/di/risk_acknowledgment_api_module.dart'
    as _i426;
import 'package:client_auth/src/features/risk_acknowledgment/data/repositories/risk_acknowledgment_repository_impl.dart'
    as _i14;
import 'package:client_auth/src/features/risk_acknowledgment/domain/repositories/risk_acknowledgment_repository.dart'
    as _i258;
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/accept_risk_acknowledgment_use_case.dart'
    as _i359;
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/get_risk_acknowledgment_use_case.dart'
    as _i101;
import 'package:client_auth/src/features/risk_acknowledgment/presentation/blocs/risk_acknowledgment/risk_acknowledgment_bloc.dart'
    as _i91;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientAuthPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final appConfigApiModule = _$AppConfigApiModule();
    final authApiModule = _$AuthApiModule();
    final registrationApiModule = _$RegistrationApiModule();
    final riskAcknowledgmentApiModule = _$RiskAcknowledgmentApiModule();
    gh.factory<_i927.GoogleClientIds>(() => _i927.GoogleClientIds.fromEnv());
    gh.singleton<_i482.StoreOpener>(() => _i387.UrlLauncherStoreOpener());
    gh.singleton<_i811.PendingIntentStore>(
      () => _i966.LocalPendingIntentStore(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i542.AppConfigApi>(
      () => appConfigApiModule.appConfigApi(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.lazySingleton<_i498.AuthApi>(
      () => authApiModule.authApi(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.lazySingleton<_i336.RegistrationApi>(
      () => registrationApiModule.registrationApi(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.lazySingleton<_i703.RiskAcknowledgmentApi>(
      () => riskAcknowledgmentApiModule.riskAcknowledgmentApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i585.AppleIdentityProvider>(
      () => _i123.SignInWithAppleIdentityProvider(),
    );
    gh.singleton<_i319.AppUpdateDismissalStore>(
      () => _i580.LocalAppUpdateDismissalStore(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i498.AuthApi>(
      () => authApiModule.protectedAuthApiClient(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
      instanceName: 'protectedAuthApi',
    );
    gh.singleton<_i392.AppConfigRemoteDataSource>(
      () => _i392.AppConfigRemoteDataSourceImpl(gh<_i542.AppConfigApi>()),
    );
    gh.singleton<_i811.RegistrationTokenHolder>(
      () => _i445.InMemoryRegistrationTokenHolder(),
    );
    gh.lazySingleton<_i664.OpenStoreUseCase>(
      () => _i664.OpenStoreUseCase(gh<_i482.StoreOpener>()),
    );
    gh.singleton<_i293.MaintenanceDismissalStore>(
      () => _i601.LocalMaintenanceDismissalStore(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i740.RegistrationRemoteDataSource>(
      () => _i740.RegistrationRemoteDataSourceImpl(gh<_i336.RegistrationApi>()),
    );
    gh.lazySingleton<_i162.ClearPendingIntentUseCase>(
      () => _i162.ClearPendingIntentUseCase(gh<_i811.PendingIntentStore>()),
    );
    gh.lazySingleton<_i806.ResolvePendingIntentUseCase>(
      () => _i806.ResolvePendingIntentUseCase(gh<_i811.PendingIntentStore>()),
    );
    gh.lazySingleton<_i517.SavePendingIntentUseCase>(
      () => _i517.SavePendingIntentUseCase(gh<_i811.PendingIntentStore>()),
    );
    gh.singleton<_i279.AuthRemoteDataSource>(
      () => _i279.AuthRemoteDataSourceImpl(gh<_i498.AuthApi>()),
    );
    gh.singleton<_i699.LegalDocumentTextRemoteDataSource>(
      () => _i699.LegalDocumentTextRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.singleton<_i644.PhoneVerificationRemoteDataSource>(
      () => _i644.PhoneVerificationRemoteDataSourceImpl(
        gh<_i498.AuthApi>(instanceName: 'protectedAuthApi'),
      ),
    );
    gh.singleton<_i124.LegalDocumentsRemoteDataSource>(
      () =>
          _i124.LegalDocumentsRemoteDataSourceImpl(gh<_i336.RegistrationApi>()),
    );
    gh.singleton<_i749.LegalDocumentTextRepository>(
      () => _i928.LegalDocumentTextRepositoryImpl(
        gh<_i699.LegalDocumentTextRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i811.PendingIntentWriter>(
      () => _i303.SavePendingIntentWriter(
        gh<_i517.SavePendingIntentUseCase>(),
        gh<_i494.Talker>(),
      ),
    );
    gh.singleton<_i509.GoogleIdentityProvider>(
      () => _i151.GoogleSignInIdentityProvider(gh<_i927.GoogleClientIds>()),
    );
    gh.singleton<_i961.RegistrationRepository>(
      () => _i68.RegistrationRepositoryImpl(
        gh<_i740.RegistrationRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.DeviceInfoService>(),
      ),
    );
    gh.singleton<_i863.RiskAcknowledgmentRemoteDataSource>(
      () => _i863.RiskAcknowledgmentRemoteDataSourceImpl(
        gh<_i703.RiskAcknowledgmentApi>(),
      ),
    );
    gh.singleton<_i258.RiskAcknowledgmentRepository>(
      () => _i14.RiskAcknowledgmentRepositoryImpl(
        gh<_i863.RiskAcknowledgmentRemoteDataSource>(),
      ),
    );
    gh.singleton<_i293.MaintenanceRepository>(
      () => _i540.MaintenanceRepositoryImpl(
        gh<_i392.AppConfigRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i1057.DismissMaintenanceBannerUseCase>(
      () => _i1057.DismissMaintenanceBannerUseCase(
        gh<_i293.MaintenanceDismissalStore>(),
      ),
    );
    gh.singleton<_i903.PhoneVerificationRepository>(
      () => _i239.PhoneVerificationRepositoryImpl(
        gh<_i644.PhoneVerificationRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.DeviceInfoService>(),
      ),
    );
    gh.lazySingleton<_i1071.DismissAppUpdateUseCase>(
      () => _i1071.DismissAppUpdateUseCase(gh<_i319.AppUpdateDismissalStore>()),
    );
    gh.singleton<_i75.AppConfigRepository>(
      () =>
          _i755.AppConfigRepositoryImpl(gh<_i392.AppConfigRemoteDataSource>()),
    );
    gh.lazySingleton<_i207.RegisterUserUseCase>(
      () => _i207.RegisterUserUseCase(
        gh<_i961.RegistrationRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
      ),
    );
    gh.lazySingleton<_i65.LoadLegalDocumentTextUseCase>(
      () => _i65.LoadLegalDocumentTextUseCase(
        gh<_i749.LegalDocumentTextRepository>(),
      ),
    );
    gh.singleton<_i296.AuthRepository>(
      () => _i201.AuthRepositoryImpl(
        gh<_i279.AuthRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.DeviceInfoService>(),
      ),
    );
    gh.lazySingleton<_i359.AcceptRiskAcknowledgmentUseCase>(
      () => _i359.AcceptRiskAcknowledgmentUseCase(
        gh<_i258.RiskAcknowledgmentRepository>(),
      ),
    );
    gh.lazySingleton<_i101.GetRiskAcknowledgmentUseCase>(
      () => _i101.GetRiskAcknowledgmentUseCase(
        gh<_i258.RiskAcknowledgmentRepository>(),
      ),
    );
    gh.singleton<_i413.LegalDocumentsRepository>(
      () => _i320.LegalDocumentsRepositoryImpl(
        gh<_i124.LegalDocumentsRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i165.LoadRegistrationDataUseCase>(
      () => _i165.LoadRegistrationDataUseCase(
        gh<_i413.LegalDocumentsRepository>(),
        gh<_i811.CatalogRepository>(),
        gh<_i811.GuestChoicesStore>(),
      ),
    );
    gh.lazySingleton<_i858.RequestSmsCodeUseCase>(
      () => _i858.RequestSmsCodeUseCase(gh<_i296.AuthRepository>()),
    );
    gh.lazySingleton<_i261.ConfirmAccountLinkUseCase>(
      () => _i261.ConfirmAccountLinkUseCase(
        gh<_i903.PhoneVerificationRepository>(),
      ),
    );
    gh.lazySingleton<_i309.RequestPhoneVerificationCodeUseCase>(
      () => _i309.RequestPhoneVerificationCodeUseCase(
        gh<_i903.PhoneVerificationRepository>(),
      ),
    );
    gh.lazySingleton<_i971.VerifyPhoneUseCase>(
      () => _i971.VerifyPhoneUseCase(gh<_i903.PhoneVerificationRepository>()),
    );
    gh.factory<_i710.AuthPhoneBloc>(
      () => _i710.AuthPhoneBloc(gh<_i858.RequestSmsCodeUseCase>()),
    );
    gh.lazySingleton<_i1044.LoadAppUpdateUseCase>(
      () => _i1044.LoadAppUpdateUseCase(
        gh<_i75.AppConfigRepository>(),
        gh<_i319.AppUpdateDismissalStore>(),
      ),
    );
    gh.factory<_i523.LegalDocumentTextCubit>(
      () =>
          _i523.LegalDocumentTextCubit(gh<_i65.LoadLegalDocumentTextUseCase>()),
    );
    gh.lazySingleton<_i773.SignInWithGoogleUseCase>(
      () => _i773.SignInWithGoogleUseCase(
        gh<_i509.GoogleIdentityProvider>(),
        gh<_i296.AuthRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
        gh<_i811.AccountRestrictionHolder>(),
      ),
    );
    gh.lazySingleton<_i631.SignInWithAppleUseCase>(
      () => _i631.SignInWithAppleUseCase(
        gh<_i585.AppleIdentityProvider>(),
        gh<_i296.AuthRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
        gh<_i811.AccountRestrictionHolder>(),
      ),
    );
    gh.factory<_i964.PhoneVerificationPhoneBloc>(
      () => _i964.PhoneVerificationPhoneBloc(
        gh<_i309.RequestPhoneVerificationCodeUseCase>(),
      ),
    );
    gh.lazySingleton<_i766.LoadMaintenanceUseCase>(
      () => _i766.LoadMaintenanceUseCase(
        gh<_i293.MaintenanceRepository>(),
        gh<_i293.MaintenanceDismissalStore>(),
      ),
    );
    gh.lazySingleton<_i1036.VerifySmsCodeUseCase>(
      () => _i1036.VerifySmsCodeUseCase(
        gh<_i296.AuthRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
        gh<_i811.AccountRestrictionHolder>(),
      ),
    );
    gh.factoryParam<
      _i474.PhoneVerificationLinkBloc,
      _i869.PhoneLinkRequired,
      dynamic
    >(
      (
        link,
        _,
      ) => _i474.PhoneVerificationLinkBloc(
        gh<_i261.ConfirmAccountLinkUseCase>(),
        link,
      ),
    );
    gh.lazySingleton<_i39.ResolveOutageUseCase>(
      () => _i39.ResolveOutageUseCase(gh<_i766.LoadMaintenanceUseCase>()),
    );
    gh.factory<_i262.RegistrationBloc>(
      () => _i262.RegistrationBloc(
        gh<_i165.LoadRegistrationDataUseCase>(),
        gh<_i207.RegisterUserUseCase>(),
      ),
    );
    gh.factoryParam<
      _i91.RiskAcknowledgmentBloc,
      _i811.AcknowledgmentKind,
      dynamic
    >(
      (
        kind,
        _,
      ) => _i91.RiskAcknowledgmentBloc(
        kind,
        gh<_i101.GetRiskAcknowledgmentUseCase>(),
        gh<_i359.AcceptRiskAcknowledgmentUseCase>(),
      ),
    );
    gh.factory<_i131.MaintenanceBloc>(
      () => _i131.MaintenanceBloc(
        gh<_i766.LoadMaintenanceUseCase>(),
        gh<_i1057.DismissMaintenanceBannerUseCase>(),
        gh<_i39.ResolveOutageUseCase>(),
      ),
    );
    gh.factoryParam<
      _i412.PhoneVerificationCodeBloc,
      _i637.PhoneNumber,
      _i369.SmsCodeRequest
    >(
      (
        phone,
        request,
      ) => _i412.PhoneVerificationCodeBloc(
        gh<_i971.VerifyPhoneUseCase>(),
        gh<_i309.RequestPhoneVerificationCodeUseCase>(),
        phone,
        request,
      ),
    );
    gh.factory<_i723.AuthProviderBloc>(
      () => _i723.AuthProviderBloc(
        gh<_i631.SignInWithAppleUseCase>(),
        gh<_i773.SignInWithGoogleUseCase>(),
      ),
    );
    gh.factory<_i986.AppUpdateBloc>(
      () => _i986.AppUpdateBloc(
        gh<_i1044.LoadAppUpdateUseCase>(),
        gh<_i1071.DismissAppUpdateUseCase>(),
        gh<_i664.OpenStoreUseCase>(),
      ),
    );
    gh.factoryParam<
      _i216.AuthCodeBloc,
      _i637.PhoneNumber,
      _i369.SmsCodeRequest
    >(
      (
        phone,
        request,
      ) => _i216.AuthCodeBloc(
        gh<_i1036.VerifySmsCodeUseCase>(),
        gh<_i858.RequestSmsCodeUseCase>(),
        phone,
        request,
      ),
    );
  }
}

class _$AppConfigApiModule extends _i929.AppConfigApiModule {}

class _$AuthApiModule extends _i30.AuthApiModule {}

class _$RegistrationApiModule extends _i603.RegistrationApiModule {}

class _$RiskAcknowledgmentApiModule extends _i426.RiskAcknowledgmentApiModule {}
