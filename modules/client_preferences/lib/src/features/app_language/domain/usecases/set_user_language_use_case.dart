import 'dart:async';

import 'package:client_preferences/src/features/app_language/domain/analytics/app_language_events.dart';
import 'package:client_preferences/src/features/app_language/domain/contracts/app_language_holder.dart';
import 'package:client_preferences/src/features/app_language/domain/repositories/app_language_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class SetUserLanguageUseCaseParams {
  const SetUserLanguageUseCaseParams({required this.language});

  /// Null is "system default".
  final UserLanguage? language;
}

@LazySingleton()
class SetUserLanguageUseCase
    extends UseCase<void, SetUserLanguageUseCaseParams> {
  SetUserLanguageUseCase(this._repo, this._holder);
  final AppLanguageRepository _repo;
  final AppLanguageHolder _holder;

  @override
  FutureEither<void> call(SetUserLanguageUseCaseParams params) => _repo
      .setLanguage(params.language)
      .then(
        (result) => result.fold(
          (failure) {
            unawaited(
              Analytics.track(
                SetAppLocaleUseCaseEvent.failure(
                  properties: {
                    AnalyticsPropertyKeys.preferenceName: 'language',
                    AnalyticsPropertyKeys.preferenceValue:
                        (params.language?.languageCode ?? 'system'),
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
            _holder.hold(params.language);
            unawaited(
              Analytics.track(
                SetAppLocaleUseCaseEvent.success(
                  properties: {
                    AnalyticsPropertyKeys.preferenceName: 'language',
                    AnalyticsPropertyKeys.preferenceValue:
                        (params.language?.languageCode ?? 'system'),
                  },
                ),
              ),
            );
            return result;
          },
        ),
      );
}
