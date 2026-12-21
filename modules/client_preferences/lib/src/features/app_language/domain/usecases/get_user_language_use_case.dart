import 'dart:async';

import 'package:client_preferences/src/features/app_language/domain/analytics/app_language_events.dart';
import 'package:client_preferences/src/features/app_language/domain/repositories/app_language_repository.dart';
import 'package:client_preferences/src/features/app_language/domain/repositories/selected_language_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@LazySingleton()
class GetUserLanguageUseCase extends UseCase<UserLanguage?, NoParams> {
  GetUserLanguageUseCase(this._repo, this._selected);
  final AppLanguageRepository _repo;
  final SelectedLanguageRepository _selected;

  @override
  FutureEither<UserLanguage?> call(NoParams params) async {
    final result = await _repo.getLanguage();
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            GetAppLocaleUseCaseEvent.failure(
              properties: {
                if (failure case BackendFailure(:final message))
                  AnalyticsPropertyKeys.failureMessage: message,
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return result;
      },
      (language) {
        _selected.hold(language);
        unawaited(Analytics.track(GetAppLocaleUseCaseEvent.success()));
        return result;
      },
    );
  }
}
