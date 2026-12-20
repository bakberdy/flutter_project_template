import 'dart:async';

import 'package:client_preferences/src/features/app_theme/domain/analytics/app_theme_events.dart';
import 'package:client_preferences/src/features/app_theme/domain/repositories/app_theme_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@LazySingleton()
class GetUserThemeUseCase extends UseCase<UserTheme?, NoParams> {
  GetUserThemeUseCase(this._repo);
  final AppThemeRepository _repo;

  @override
  FutureEither<UserTheme?> call(NoParams params) async {
    final result = await _repo.getTheme();
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            GetUserThemeUseCaseEvent.failure(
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
      (_) {
        unawaited(Analytics.track(GetUserThemeUseCaseEvent.success()));
        return result;
      },
    );
  }
}
