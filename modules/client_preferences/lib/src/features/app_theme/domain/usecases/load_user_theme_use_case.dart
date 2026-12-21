import 'dart:async';

import 'package:client_preferences/src/features/app_theme/domain/analytics/app_theme_events.dart';
import 'package:client_preferences/src/features/app_theme/domain/repositories/app_theme_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads the stored theme. When none is stored yet, the system theme
/// becomes the stored choice and is returned; a failure to store it does
/// not fail the load.
@LazySingleton()
class LoadUserThemeUseCase extends UseCase<UserTheme, NoParams> {
  LoadUserThemeUseCase(this._repo);

  final AppThemeRepository _repo;

  @override
  FutureEither<UserTheme> call(NoParams params) async {
    final result = await _repo.getTheme();
    return result.fold<FutureEither<UserTheme>>(
      (failure) async {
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
        return Left(failure);
      },
      (theme) async {
        unawaited(Analytics.track(GetUserThemeUseCaseEvent.success()));
        if (theme != null) return Right(theme);
        // A failure to store the default is not a failure to load.
        await _repo.setTheme(UserTheme.system);
        return const Right(UserTheme.system);
      },
    );
  }
}
