import 'dart:async';

import 'package:client_preferences/src/features/user_preferences/domain/analytics/settings_events.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the consents in the given interface language (`ru`, `kk` or `en`).
/// A failed load is tracked once, without any value.
@lazySingleton
class LoadConsentsUseCase extends UseCase<List<Consent>, String> {
  LoadConsentsUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  FutureEither<List<Consent>> call(String languageCode) async {
    final result = await _repository.consents(languageCode: languageCode);
    result.fold(
      (failure) => unawaited(
        Analytics.track(SettingsUseCaseEvent.failure('load', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
