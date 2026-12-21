// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_preferences/src/common/data/datasources/settings_data_source.dart'
    as _i890;
import 'package:client_preferences/src/common/data/datasources/user_preferences_local_data_source.dart'
    as _i1037;
import 'package:client_preferences/src/common/data/repositories/interface_language_repository_impl.dart'
    as _i606;
import 'package:client_preferences/src/common/domain/repositories/interface_language_repository.dart'
    as _i769;
import 'package:client_preferences/src/features/app_language/data/datasources/system_app_language_data_source.dart'
    as _i1040;
import 'package:client_preferences/src/features/app_language/data/interceptors/accept_language_headers_provider.dart'
    as _i272;
import 'package:client_preferences/src/features/app_language/data/repositories/app_language_repository_impl.dart'
    as _i157;
import 'package:client_preferences/src/features/app_language/data/repositories/in_memory_selected_language_repository.dart'
    as _i600;
import 'package:client_preferences/src/features/app_language/domain/app_language_domain.dart'
    as _i724;
import 'package:client_preferences/src/features/app_language/domain/repositories/app_language_repository.dart'
    as _i876;
import 'package:client_preferences/src/features/app_language/domain/repositories/selected_language_repository.dart'
    as _i850;
import 'package:client_preferences/src/features/app_language/domain/usecases/get_user_language_use_case.dart'
    as _i19;
import 'package:client_preferences/src/features/app_language/domain/usecases/set_user_language_use_case.dart'
    as _i318;
import 'package:client_preferences/src/features/app_language/domain/usecases/watch_user_language_use_case.dart'
    as _i741;
import 'package:client_preferences/src/features/app_language/presentation/blocs/locale/locale_bloc.dart'
    as _i1025;
import 'package:client_preferences/src/features/app_theme/data/repositories/app_theme_repository_impl.dart'
    as _i956;
import 'package:client_preferences/src/features/app_theme/domain/repositories/app_theme_repository.dart'
    as _i540;
import 'package:client_preferences/src/features/app_theme/domain/usecases/get_user_theme_use_case.dart'
    as _i225;
import 'package:client_preferences/src/features/app_theme/domain/usecases/load_user_theme_use_case.dart'
    as _i525;
import 'package:client_preferences/src/features/app_theme/domain/usecases/resolve_applied_theme_use_case.dart'
    as _i628;
import 'package:client_preferences/src/features/app_theme/domain/usecases/set_user_theme_use_case.dart'
    as _i1052;
import 'package:client_preferences/src/features/app_theme/presentation/blocs/theme/theme_bloc.dart'
    as _i40;
import 'package:client_preferences/src/features/consents/data/repositories/consents_repository_impl.dart'
    as _i60;
import 'package:client_preferences/src/features/consents/domain/consents_domain.dart'
    as _i543;
import 'package:client_preferences/src/features/consents/domain/repositories/consents_repository.dart'
    as _i88;
import 'package:client_preferences/src/features/consents/domain/usecases/load_consents_use_case.dart'
    as _i112;
import 'package:client_preferences/src/features/consents/domain/usecases/set_consent_use_case.dart'
    as _i160;
import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_data_source.dart'
    as _i986;
import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_local_data_source.dart'
    as _i1065;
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
import 'package:client_preferences/src/features/settings/presentation/blocs/settings/settings_bloc.dart'
    as _i1019;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;

class ClientPreferencesPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i628.ResolveAppliedThemeUseCase>(
      () => const _i628.ResolveAppliedThemeUseCase(),
    );
    gh.singleton<_i1040.SystemAppLanguageDataSource>(
      () => _i1040.SystemAppLanguageDataSourceImpl(),
    );
    gh.singleton<_i850.SelectedLanguageRepository>(
      () => _i600.InMemorySelectedLanguageRepository(),
    );
    gh.singleton<_i1065.LegalDocumentsLocalDataSource>(
      () => _i1065.LegalDocumentsLocalDataSourceImpl(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i1037.UserPreferencesLocalDataSource>(
      () => _i1037.UserPreferencesLocalDataSourceImpl(
        localStorage: gh<_i494.LocalStorage>(),
      ),
    );
    gh.lazySingleton<_i741.WatchUserLanguageUseCase>(
      () => _i741.WatchUserLanguageUseCase(
        gh<_i850.SelectedLanguageRepository>(),
      ),
    );
    gh.singleton<_i769.InterfaceLanguageRepository>(
      () =>
          _i606.InterfaceLanguageRepositoryImpl(gh<_i890.SettingsDataSource>()),
    );
    gh.lazySingleton<_i272.AcceptLanguageHeadersProvider>(
      () => _i272.AcceptLanguageHeadersProvider(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i88.ConsentsRepository>(
      () => _i60.ConsentsRepositoryImpl(gh<_i890.SettingsDataSource>()),
    );
    gh.lazySingleton<_i112.LoadConsentsUseCase>(
      () => _i112.LoadConsentsUseCase(gh<_i88.ConsentsRepository>()),
    );
    gh.lazySingleton<_i160.SetConsentUseCase>(
      () => _i160.SetConsentUseCase(gh<_i88.ConsentsRepository>()),
    );
    gh.singleton<_i123.LegalDocumentsRepository>(
      () => _i959.LegalDocumentsRepositoryImpl(
        gh<_i986.LegalDocumentsDataSource>(),
        gh<_i1065.LegalDocumentsLocalDataSource>(),
      ),
    );
    gh.singleton<_i540.AppThemeRepository>(
      () => _i956.AppThemeRepositoryImpl(
        gh<_i1037.UserPreferencesLocalDataSource>(),
      ),
    );
    gh.singleton<_i876.AppLanguageRepository>(
      () => _i157.AppLanguageRepositoryImpl(
        gh<_i1037.UserPreferencesLocalDataSource>(),
        gh<_i769.InterfaceLanguageRepository>(),
        gh<_i1040.SystemAppLanguageDataSource>(),
      ),
    );
    gh.lazySingleton<_i1072.LoadLegalDocumentUseCase>(
      () =>
          _i1072.LoadLegalDocumentUseCase(gh<_i123.LegalDocumentsRepository>()),
    );
    gh.lazySingleton<_i930.LoadLegalDocumentsUseCase>(
      () =>
          _i930.LoadLegalDocumentsUseCase(gh<_i123.LegalDocumentsRepository>()),
    );
    gh.factory<_i564.LegalDocumentBloc>(
      () => _i564.LegalDocumentBloc(gh<_i1072.LoadLegalDocumentUseCase>()),
    );
    gh.lazySingleton<_i19.GetUserLanguageUseCase>(
      () => _i19.GetUserLanguageUseCase(
        gh<_i876.AppLanguageRepository>(),
        gh<_i850.SelectedLanguageRepository>(),
      ),
    );
    gh.lazySingleton<_i318.SetUserLanguageUseCase>(
      () => _i318.SetUserLanguageUseCase(
        gh<_i876.AppLanguageRepository>(),
        gh<_i850.SelectedLanguageRepository>(),
      ),
    );
    gh.factory<_i1019.SettingsBloc>(
      () => _i1019.SettingsBloc(
        gh<_i543.LoadConsentsUseCase>(),
        gh<_i543.SetConsentUseCase>(),
        gh<_i724.WatchUserLanguageUseCase>(),
      ),
    );
    gh.lazySingleton<_i225.GetUserThemeUseCase>(
      () => _i225.GetUserThemeUseCase(gh<_i540.AppThemeRepository>()),
    );
    gh.lazySingleton<_i1052.SetUserThemeUseCase>(
      () => _i1052.SetUserThemeUseCase(gh<_i540.AppThemeRepository>()),
    );
    gh.factory<_i1025.LocaleBloc>(
      () => _i1025.LocaleBloc(
        gh<_i19.GetUserLanguageUseCase>(),
        gh<_i318.SetUserLanguageUseCase>(),
      ),
    );
    gh.factory<_i740.LegalDocumentsBloc>(
      () => _i740.LegalDocumentsBloc(gh<_i930.LoadLegalDocumentsUseCase>()),
    );
    gh.lazySingleton<_i525.LoadUserThemeUseCase>(
      () => _i525.LoadUserThemeUseCase(
        gh<_i225.GetUserThemeUseCase>(),
        gh<_i1052.SetUserThemeUseCase>(),
      ),
    );
    gh.factory<_i40.ThemeBloc>(
      () => _i40.ThemeBloc(
        gh<_i525.LoadUserThemeUseCase>(),
        gh<_i1052.SetUserThemeUseCase>(),
        gh<_i628.ResolveAppliedThemeUseCase>(),
      ),
    );
  }
}
