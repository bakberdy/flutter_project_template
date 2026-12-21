import 'dart:async';

import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/features/app_language/domain/analytics/app_language_events.dart';
import 'package:client_preferences/src/features/app_language/domain/repositories/app_language_repository.dart';
import 'package:client_preferences/src/features/app_language/domain/repositories/selected_language_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class SetUserLanguageUseCaseParams {
  const SetUserLanguageUseCaseParams({required this.languageCode});

  /// Null is "system default".
  final String? languageCode;
}

@LazySingleton()
class SetUserLanguageUseCase
    extends UseCase<void, SetUserLanguageUseCaseParams> {
  SetUserLanguageUseCase(this._repo, this._selected);
  final AppLanguageRepository _repo;
  final SelectedLanguageRepository _selected;

  /// Stores the language of [SetUserLanguageUseCaseParams.languageCode].
  /// A code the app does not support stores nothing and fails.
  @override
  FutureEither<void> call(SetUserLanguageUseCaseParams params) {
    final code = params.languageCode;
    if (code == null) return _store(null);
    final language = UserLanguage.fromLanguageCode(code);
    final supported = ClientPreferencesConstants.supportedLocales.any(
      (locale) => locale.languageCode == code,
    );
    if (language == null || !supported) {
      return Future.value(
        const Left(UnknownFailure(source: 'set_user_language')),
      );
    }
    return _store(language);
  }

  FutureEither<void> _store(UserLanguage? language) => _repo
      .setLanguage(language)
      .then(
        (result) => result.fold(
          (failure) {
            unawaited(
              Analytics.track(
                SetAppLocaleUseCaseEvent.failure(
                  properties: {
                    AnalyticsPropertyKeys.preferenceName: 'language',
                    AnalyticsPropertyKeys.preferenceValue:
                        (language?.languageCode ?? 'system'),
                    if (failure case BackendFailure(:final message))
                      AnalyticsPropertyKeys.failureMessage: message,
                    AnalyticsPropertyKeys.failureType:
                        failure.details?.type.name,
                    AnalyticsPropertyKeys.failureSource: failure.source,
                  },
                ),
              ),
            );
            return result;
          },
          (_) {
            _selected.hold(language);
            unawaited(
              Analytics.track(
                SetAppLocaleUseCaseEvent.success(
                  properties: {
                    AnalyticsPropertyKeys.preferenceName: 'language',
                    AnalyticsPropertyKeys.preferenceValue:
                        (language?.languageCode ?? 'system'),
                  },
                ),
              ),
            );
            return result;
          },
        ),
      );
}
