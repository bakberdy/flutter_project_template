// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_preferences/src/common/domain/interface_language_sync.dart'
    as _i883;
import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_local_data_source.dart'
    as _i1065;
import 'package:client_preferences/src/features/legal_documents/data/datasources/published_legal_documents_remote_data_source.dart'
    as _i236;
import 'package:client_preferences/src/features/legal_documents/data/repositories/legal_documents_repository_impl.dart'
    as _i959;
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart'
    as _i123;
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_document_use_case.dart'
    as _i1072;
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_documents_use_case.dart'
    as _i930;
import 'package:client_preferences/src/features/legal_documents/presentation/blocs/legal_document/legal_document_bloc.dart'
    as _i564;
import 'package:client_preferences/src/features/legal_documents/presentation/blocs/legal_documents/legal_documents_bloc.dart'
    as _i740;
import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart'
    as _i850;
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_remote_data_source.dart'
    as _i897;
import 'package:client_preferences/src/features/user_preferences/data/datasources/system_app_language_data_source.dart'
    as _i915;
import 'package:client_preferences/src/features/user_preferences/data/datasources/user_preferences_local_data_source.dart'
    as _i937;
import 'package:client_preferences/src/features/user_preferences/data/di/settings_api_module.dart'
    as _i906;
import 'package:client_preferences/src/features/user_preferences/data/interceptors/accept_language_headers_provider.dart'
    as _i176;
import 'package:client_preferences/src/features/user_preferences/data/repositories/settings_marketing_consent_store.dart'
    as _i422;
import 'package:client_preferences/src/features/user_preferences/data/repositories/settings_repository_impl.dart'
    as _i690;
import 'package:client_preferences/src/features/user_preferences/data/repositories/user_preferences_repository_impl.dart'
    as _i233;
import 'package:client_preferences/src/features/user_preferences/data/services/interface_language_sync_impl.dart'
    as _i433;
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart'
    as _i762;
import 'package:client_preferences/src/features/user_preferences/domain/repositories/user_preferences_repository.dart'
    as _i796;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/get_user_language_use_case.dart'
    as _i973;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/get_user_theme_use_case.dart'
    as _i434;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_settings_use_case.dart'
    as _i948;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_user_theme_use_case.dart'
    as _i180;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_consent_use_case.dart'
    as _i225;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_feed_personalized_use_case.dart'
    as _i267;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_language_use_case.dart'
    as _i73;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_theme_use_case.dart'
    as _i212;
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/locale/locale_bloc.dart'
    as _i1005;
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/settings/settings_bloc.dart'
    as _i656;
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/theme/theme_bloc.dart'
    as _i86;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientPreferencesPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final settingsApiModule = _$SettingsApiModule();
    gh.singleton<_i937.UserPreferencesLocalDataSource>(
      () => _i937.UserPreferencesLocalDataSourceImpl(
        localStorage: gh<_i494.LocalStorage>(),
      ),
    );
    gh.singleton<_i915.SystemAppLanguageDataSource>(
      () => _i915.SystemAppLanguageDataSourceImpl(),
    );
    gh.lazySingleton<_i850.SettingsApi>(
      () => settingsApiModule.settingsApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i1065.LegalDocumentsLocalDataSource>(
      () => _i1065.LegalDocumentsLocalDataSourceImpl(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i897.SettingsRemoteDataSource>(
      () => _i897.SettingsRemoteDataSourceImpl(gh<_i850.SettingsApi>()),
    );
    gh.singleton<_i762.SettingsRepository>(
      () => _i690.SettingsRepositoryImpl(gh<_i897.SettingsRemoteDataSource>()),
    );
    gh.singleton<_i811.MarketingConsentStore>(
      () => _i422.SettingsMarketingConsentStore(gh<_i762.SettingsRepository>()),
    );
    gh.singleton<_i236.PublishedLegalDocumentsRemoteDataSource>(
      () => _i236.PublishedLegalDocumentsRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.singleton<_i883.InterfaceLanguageSync>(
      () =>
          _i433.InterfaceLanguageSyncImpl(gh<_i897.SettingsRemoteDataSource>()),
    );
    gh.lazySingleton<_i948.LoadSettingsUseCase>(
      () => _i948.LoadSettingsUseCase(gh<_i762.SettingsRepository>()),
    );
    gh.lazySingleton<_i225.SetConsentUseCase>(
      () => _i225.SetConsentUseCase(gh<_i762.SettingsRepository>()),
    );
    gh.lazySingleton<_i267.SetFeedPersonalizedUseCase>(
      () => _i267.SetFeedPersonalizedUseCase(gh<_i762.SettingsRepository>()),
    );
    gh.lazySingleton<_i176.AcceptLanguageHeadersProvider>(
      () => _i176.AcceptLanguageHeadersProvider(gh<_i494.LocalStorage>()),
    );
    gh.factory<_i656.SettingsBloc>(
      () => _i656.SettingsBloc(
        gh<_i948.LoadSettingsUseCase>(),
        gh<_i267.SetFeedPersonalizedUseCase>(),
        gh<_i225.SetConsentUseCase>(),
      ),
    );
    gh.singleton<_i123.LegalDocumentsRepository>(
      () => _i959.LegalDocumentsRepositoryImpl(
        gh<_i236.PublishedLegalDocumentsRemoteDataSource>(),
        gh<_i1065.LegalDocumentsLocalDataSource>(),
      ),
    );
    gh.singleton<_i796.UserPreferencesRepository>(
      () => _i233.UserPreferencesRepositoryImpl(
        gh<_i937.UserPreferencesLocalDataSource>(),
        gh<_i883.InterfaceLanguageSync>(),
        gh<_i915.SystemAppLanguageDataSource>(),
      ),
    );
    gh.lazySingleton<_i973.GetUserLanguageUseCase>(
      () => _i973.GetUserLanguageUseCase(gh<_i796.UserPreferencesRepository>()),
    );
    gh.lazySingleton<_i434.GetUserThemeUseCase>(
      () => _i434.GetUserThemeUseCase(gh<_i796.UserPreferencesRepository>()),
    );
    gh.lazySingleton<_i73.SetUserLanguageUseCase>(
      () => _i73.SetUserLanguageUseCase(gh<_i796.UserPreferencesRepository>()),
    );
    gh.lazySingleton<_i212.SetUserThemeUseCase>(
      () => _i212.SetUserThemeUseCase(gh<_i796.UserPreferencesRepository>()),
    );
    gh.lazySingleton<_i1072.LoadLegalDocumentUseCase>(
      () =>
          _i1072.LoadLegalDocumentUseCase(gh<_i123.LegalDocumentsRepository>()),
    );
    gh.lazySingleton<_i930.LoadLegalDocumentsUseCase>(
      () =>
          _i930.LoadLegalDocumentsUseCase(gh<_i123.LegalDocumentsRepository>()),
    );
    gh.factory<_i1005.LocaleBloc>(
      () => _i1005.LocaleBloc(
        gh<_i973.GetUserLanguageUseCase>(),
        gh<_i73.SetUserLanguageUseCase>(),
      ),
    );
    gh.factory<_i564.LegalDocumentBloc>(
      () => _i564.LegalDocumentBloc(gh<_i1072.LoadLegalDocumentUseCase>()),
    );
    gh.lazySingleton<_i180.LoadUserThemeUseCase>(
      () => _i180.LoadUserThemeUseCase(
        gh<_i434.GetUserThemeUseCase>(),
        gh<_i212.SetUserThemeUseCase>(),
      ),
    );
    gh.factory<_i740.LegalDocumentsBloc>(
      () => _i740.LegalDocumentsBloc(gh<_i930.LoadLegalDocumentsUseCase>()),
    );
    gh.factory<_i86.ThemeBloc>(
      () => _i86.ThemeBloc(
        gh<_i180.LoadUserThemeUseCase>(),
        gh<_i212.SetUserThemeUseCase>(),
      ),
    );
  }
}

class _$SettingsApiModule extends _i906.SettingsApiModule {}
