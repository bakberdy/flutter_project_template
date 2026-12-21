// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart'
    as _i838;
import 'package:client_auth/src/common/data/datasources/auth_remote_data_source.dart'
    as _i663;
import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart'
    as _i699;
import 'package:client_auth/src/common/data/datasources/phone_verification_remote_data_source.dart'
    as _i824;
import 'package:client_auth/src/common/data/repositories/auth_repository_impl.dart'
    as _i657;
import 'package:client_auth/src/common/data/repositories/legal_document_text_repository_impl.dart'
    as _i928;
import 'package:client_auth/src/common/data/repositories/phone_verification_repository_impl.dart'
    as _i12;
import 'package:client_auth/src/common/data/storage/in_memory_registration_token_holder.dart'
    as _i1073;
import 'package:client_auth/src/common/domain/entities/phone_number.dart'
    as _i1040;
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart'
    as _i665;
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart'
    as _i264;
import 'package:client_auth/src/common/domain/repositories/auth_repository.dart'
    as _i760;
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart'
    as _i749;
import 'package:client_auth/src/common/domain/repositories/phone_verification_repository.dart'
    as _i712;
import 'package:client_auth/src/common/domain/usecases/load_legal_document_text_use_case.dart'
    as _i65;
import 'package:client_auth/src/common/domain/usecases/watch_countdown_use_case.dart'
    as _i565;
import 'package:client_auth/src/common/presentation/blocs/countdown/countdown_bloc.dart'
    as _i401;
import 'package:client_auth/src/common/presentation/blocs/legal_document_text/legal_document_text_bloc.dart'
    as _i344;
import 'package:client_auth/src/features/account_link/domain/usecases/confirm_account_link_use_case.dart'
    as _i970;
import 'package:client_auth/src/features/account_link/presentation/blocs/phone_verification_link/phone_verification_link_bloc.dart'
    as _i909;
import 'package:client_auth/src/features/app_update/data/repositories/app_config_repository_impl.dart'
    as _i755;
import 'package:client_auth/src/features/app_update/data/services/url_launcher_store_opener.dart'
    as _i387;
import 'package:client_auth/src/features/app_update/data/storage/local_app_update_dismissal_store.dart'
    as _i580;
import 'package:client_auth/src/features/app_update/domain/repositories/app_config_repository.dart'
    as _i75;
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_store.dart'
    as _i319;
import 'package:client_auth/src/features/app_update/domain/repositories/store_opener.dart'
    as _i482;
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_app_update_use_case.dart'
    as _i1071;
import 'package:client_auth/src/features/app_update/domain/usecases/load_app_update_use_case.dart'
    as _i1044;
import 'package:client_auth/src/features/app_update/domain/usecases/open_store_use_case.dart'
    as _i664;
import 'package:client_auth/src/features/app_update/presentation/blocs/app_update/app_update_bloc.dart'
    as _i986;
import 'package:client_auth/src/features/maintenance/data/repositories/maintenance_repository_impl.dart'
    as _i618;
import 'package:client_auth/src/features/maintenance/data/storage/local_maintenance_dismissal_store.dart'
    as _i945;
import 'package:client_auth/src/features/maintenance/domain/repositories/maintenance_repository.dart'
    as _i313;
import 'package:client_auth/src/features/maintenance/domain/usecases/dismiss_maintenance_banner_use_case.dart'
    as _i352;
import 'package:client_auth/src/features/maintenance/domain/usecases/load_maintenance_use_case.dart'
    as _i582;
import 'package:client_auth/src/features/maintenance/domain/usecases/resolve_outage_use_case.dart'
    as _i463;
import 'package:client_auth/src/features/maintenance/presentation/blocs/maintenance/maintenance_bloc.dart'
    as _i432;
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
import 'package:client_auth/src/features/phone_verification/domain/usecases/request_phone_verification_code_use_case.dart'
    as _i419;
import 'package:client_auth/src/features/phone_verification/domain/usecases/resend_phone_verification_code_use_case.dart'
    as _i653;
import 'package:client_auth/src/features/phone_verification/domain/usecases/verify_phone_use_case.dart'
    as _i250;
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_code/phone_verification_code_bloc.dart'
    as _i473;
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_phone/phone_verification_phone_bloc.dart'
    as _i29;
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart'
    as _i124;
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart'
    as _i740;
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
import 'package:client_auth/src/features/registration/domain/usecases/update_registration_consents_use_case.dart'
    as _i103;
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart'
    as _i261;
import 'package:client_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart'
    as _i277;
import 'package:client_auth/src/features/sign_in_with_phone/domain/sign_in_with_phone_domain.dart'
    as _i431;
import 'package:client_auth/src/features/sign_in_with_phone/domain/usecases/request_sms_code_use_case.dart'
    as _i101;
import 'package:client_auth/src/features/sign_in_with_phone/domain/usecases/verify_sms_code_use_case.dart'
    as _i230;
import 'package:client_auth/src/features/sign_in_with_phone/presentation/blocs/auth_code/auth_code_bloc.dart'
    as _i925;
import 'package:client_auth/src/features/sign_in_with_provider/data/di/identity_provider_module.dart'
    as _i888;
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/google_client_ids.dart'
    as _i794;
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/apple_identity_provider.dart'
    as _i959;
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/google_identity_provider.dart'
    as _i206;
import 'package:client_auth/src/features/sign_in_with_provider/domain/sign_in_with_provider_domain.dart'
    as _i315;
import 'package:client_auth/src/features/sign_in_with_provider/domain/usecases/get_auth_providers_use_case.dart'
    as _i669;
import 'package:client_auth/src/features/sign_in_with_provider/domain/usecases/sign_in_with_provider_use_case.dart'
    as _i754;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

const String _noGms = 'noGms';
const String _gms = 'gms';

class ClientAuthPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final identityProviderModule = _$IdentityProviderModule();
    gh.factory<_i794.GoogleClientIds>(() => _i794.GoogleClientIds.fromEnv());
    gh.singleton<_i959.AppleIdentityProvider>(
      () => identityProviderModule.appleIdentityProvider(),
    );
    gh.lazySingleton<_i565.WatchCountdownUseCase>(
      () => const _i565.WatchCountdownUseCase(),
    );
    gh.lazySingleton<_i103.UpdateRegistrationConsentsUseCase>(
      () => _i103.UpdateRegistrationConsentsUseCase(),
    );
    gh.singleton<_i811.RegistrationTokenHolder>(
      () => _i1073.InMemoryRegistrationTokenHolder(),
    );
    gh.singleton<_i961.RegistrationRepository>(
      () => _i68.RegistrationRepositoryImpl(
        gh<_i740.RegistrationRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.DeviceInfoService>(),
      ),
    );
    gh.singleton<_i482.StoreOpener>(() => _i387.UrlLauncherStoreOpener());
    gh.singleton<_i760.AuthRepository>(
      () => _i657.AuthRepositoryImpl(
        gh<_i663.AuthRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.DeviceInfoService>(),
      ),
    );
    gh.singleton<_i206.GoogleIdentityProvider>(
      () => identityProviderModule.unavailableGoogleIdentityProvider(),
      registerFor: {_noGms},
    );
    gh.lazySingleton<_i101.RequestSmsCodeUseCase>(
      () => _i101.RequestSmsCodeUseCase(gh<_i760.AuthRepository>()),
    );
    gh.singleton<_i811.PendingIntentStore>(
      () => _i966.LocalPendingIntentStore(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i313.MaintenanceDismissalStore>(
      () => _i945.LocalMaintenanceDismissalStore(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i352.DismissMaintenanceBannerUseCase>(
      () => _i352.DismissMaintenanceBannerUseCase(
        gh<_i313.MaintenanceDismissalStore>(),
      ),
    );
    gh.singleton<_i319.AppUpdateDismissalStore>(
      () => _i580.LocalAppUpdateDismissalStore(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i207.RegisterUserUseCase>(
      () => _i207.RegisterUserUseCase(
        gh<_i961.RegistrationRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
      ),
    );
    gh.lazySingleton<_i664.OpenStoreUseCase>(
      () => _i664.OpenStoreUseCase(gh<_i482.StoreOpener>()),
    );
    gh.factoryParam<_i401.CountdownBloc, DateTime, dynamic>(
      (
        until,
        _,
      ) => _i401.CountdownBloc(
        gh<_i565.WatchCountdownUseCase>(),
        until,
      ),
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
    gh.lazySingleton<_i230.VerifySmsCodeUseCase>(
      () => _i230.VerifySmsCodeUseCase(
        gh<_i760.AuthRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
        gh<_i811.AccountRestrictionHolder>(),
      ),
    );
    gh.singleton<_i313.MaintenanceRepository>(
      () => _i618.MaintenanceRepositoryImpl(
        gh<_i838.AppConfigRemoteDataSource>(),
      ),
    );
    gh.singleton<_i712.PhoneVerificationRepository>(
      () => _i12.PhoneVerificationRepositoryImpl(
        gh<_i824.PhoneVerificationRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.DeviceInfoService>(),
      ),
    );
    gh.singleton<_i413.LegalDocumentsRepository>(
      () => _i320.LegalDocumentsRepositoryImpl(
        gh<_i124.LegalDocumentsRemoteDataSource>(),
      ),
    );
    gh.singleton<_i206.GoogleIdentityProvider>(
      () => identityProviderModule.googleIdentityProvider(
        gh<_i794.GoogleClientIds>(),
      ),
      registerFor: {_gms},
    );
    gh.lazySingleton<_i754.SignInWithProviderUseCase>(
      () => _i754.SignInWithProviderUseCase(
        gh<_i959.AppleIdentityProvider>(),
        gh<_i206.GoogleIdentityProvider>(),
        gh<_i760.AuthRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
        gh<_i811.AccountRestrictionHolder>(),
      ),
    );
    gh.singleton<_i75.AppConfigRepository>(
      () =>
          _i755.AppConfigRepositoryImpl(gh<_i838.AppConfigRemoteDataSource>()),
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
    gh.lazySingleton<_i1044.LoadAppUpdateUseCase>(
      () => _i1044.LoadAppUpdateUseCase(
        gh<_i75.AppConfigRepository>(),
        gh<_i319.AppUpdateDismissalStore>(),
      ),
    );
    gh.lazySingleton<_i1071.DismissAppUpdateUseCase>(
      () => _i1071.DismissAppUpdateUseCase(gh<_i319.AppUpdateDismissalStore>()),
    );
    gh.factoryParam<
      _i925.AuthCodeBloc,
      _i1040.PhoneNumber,
      _i264.SmsCodeRequest
    >(
      (
        phone,
        request,
      ) => _i925.AuthCodeBloc(
        gh<_i230.VerifySmsCodeUseCase>(),
        gh<_i101.RequestSmsCodeUseCase>(),
        phone,
        request,
      ),
    );
    gh.lazySingleton<_i582.LoadMaintenanceUseCase>(
      () => _i582.LoadMaintenanceUseCase(
        gh<_i313.MaintenanceRepository>(),
        gh<_i313.MaintenanceDismissalStore>(),
      ),
    );
    gh.lazySingleton<_i669.GetAuthProvidersUseCase>(
      () => _i669.GetAuthProvidersUseCase(
        gh<_i959.AppleIdentityProvider>(),
        gh<_i206.GoogleIdentityProvider>(),
      ),
    );
    gh.lazySingleton<_i65.LoadLegalDocumentTextUseCase>(
      () => _i65.LoadLegalDocumentTextUseCase(
        gh<_i749.LegalDocumentTextRepository>(),
      ),
    );
    gh.lazySingleton<_i165.LoadRegistrationDataUseCase>(
      () => _i165.LoadRegistrationDataUseCase(
        gh<_i413.LegalDocumentsRepository>(),
      ),
    );
    gh.lazySingleton<_i970.ConfirmAccountLinkUseCase>(
      () => _i970.ConfirmAccountLinkUseCase(
        gh<_i712.PhoneVerificationRepository>(),
      ),
    );
    gh.lazySingleton<_i419.RequestPhoneVerificationCodeUseCase>(
      () => _i419.RequestPhoneVerificationCodeUseCase(
        gh<_i712.PhoneVerificationRepository>(),
      ),
    );
    gh.lazySingleton<_i250.VerifyPhoneUseCase>(
      () => _i250.VerifyPhoneUseCase(gh<_i712.PhoneVerificationRepository>()),
    );
    gh.factory<_i261.RegistrationBloc>(
      () => _i261.RegistrationBloc(
        gh<_i165.LoadRegistrationDataUseCase>(),
        gh<_i103.UpdateRegistrationConsentsUseCase>(),
        gh<_i207.RegisterUserUseCase>(),
      ),
    );
    gh.factory<_i277.SignInBloc>(
      () => _i277.SignInBloc(
        gh<_i315.GetAuthProvidersUseCase>(),
        gh<_i431.RequestSmsCodeUseCase>(),
        gh<_i315.SignInWithProviderUseCase>(),
      ),
    );
    gh.lazySingleton<_i463.ResolveOutageUseCase>(
      () => _i463.ResolveOutageUseCase(gh<_i582.LoadMaintenanceUseCase>()),
    );
    gh.factoryParam<
      _i909.PhoneVerificationLinkBloc,
      _i665.PhoneLinkRequired,
      dynamic
    >(
      (
        link,
        _,
      ) => _i909.PhoneVerificationLinkBloc(
        gh<_i970.ConfirmAccountLinkUseCase>(),
        link,
      ),
    );
    gh.factory<_i986.AppUpdateBloc>(
      () => _i986.AppUpdateBloc(
        gh<_i1044.LoadAppUpdateUseCase>(),
        gh<_i1071.DismissAppUpdateUseCase>(),
        gh<_i664.OpenStoreUseCase>(),
      ),
    );
    gh.lazySingleton<_i653.ResendPhoneVerificationCodeUseCase>(
      () => _i653.ResendPhoneVerificationCodeUseCase(
        gh<_i419.RequestPhoneVerificationCodeUseCase>(),
      ),
    );
    gh.factory<_i29.PhoneVerificationPhoneBloc>(
      () => _i29.PhoneVerificationPhoneBloc(
        gh<_i419.RequestPhoneVerificationCodeUseCase>(),
      ),
    );
    gh.factory<_i432.MaintenanceBloc>(
      () => _i432.MaintenanceBloc(
        gh<_i582.LoadMaintenanceUseCase>(),
        gh<_i352.DismissMaintenanceBannerUseCase>(),
        gh<_i463.ResolveOutageUseCase>(),
      ),
    );
    gh.factory<_i344.LegalDocumentTextBloc>(
      () =>
          _i344.LegalDocumentTextBloc(gh<_i65.LoadLegalDocumentTextUseCase>()),
    );
    gh.factoryParam<
      _i473.PhoneVerificationCodeBloc,
      _i1040.PhoneNumber,
      _i264.SmsCodeRequest
    >(
      (
        phone,
        request,
      ) => _i473.PhoneVerificationCodeBloc(
        gh<_i250.VerifyPhoneUseCase>(),
        gh<_i653.ResendPhoneVerificationCodeUseCase>(),
        phone,
        request,
      ),
    );
  }
}

class _$IdentityProviderModule extends _i888.IdentityProviderModule {}
