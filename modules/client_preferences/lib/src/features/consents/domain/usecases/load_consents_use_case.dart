import 'dart:async';

import 'package:client_preferences/src/features/consents/domain/analytics/consents_events.dart';
import 'package:client_preferences/src/features/consents/domain/entities/consent_choices.dart';
import 'package:client_preferences/src/features/consents/domain/repositories/consents_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the consents in the given interface language (`ru`, `kk` or `en`).
/// A failed load is tracked once, without any value.
@lazySingleton
class LoadConsentsUseCase extends UseCase<ConsentChoices, String> {
  LoadConsentsUseCase(this._repository);

  final ConsentsRepository _repository;

  @override
  FutureEither<ConsentChoices> call(String languageCode) async {
    final result = await _repository.consents(languageCode: languageCode);
    result.fold(
      (failure) => unawaited(
        Analytics.track(ConsentsUseCaseEvent.failure('load', failure)),
      ),
      (_) {},
    );
    return result.map(ConsentChoices.of);
  }
}
