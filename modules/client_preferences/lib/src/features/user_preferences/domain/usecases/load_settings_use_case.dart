import 'dart:async';

import 'package:client_preferences/src/features/user_preferences/domain/analytics/settings_events.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/settings_data.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the settings and the consents (BRQ-02 S4). A failed load is
/// tracked once, without any value.
@lazySingleton
class LoadSettingsUseCase extends UseCase<SettingsData, NoParams> {
  LoadSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  FutureEither<SettingsData> call(NoParams params) async {
    final result = await _repository.load();
    result.fold(
      (failure) => unawaited(
        Analytics.track(SettingsUseCaseEvent.failure('load', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
