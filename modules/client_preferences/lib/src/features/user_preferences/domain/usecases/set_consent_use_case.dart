import 'dart:async';

import 'package:client_preferences/src/features/user_preferences/domain/analytics/settings_events.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class SetConsentParams extends Equatable {
  const SetConsentParams({
    required this.consent,
    required this.granted,
    required this.languageCode,
  });

  /// The consent as shown: its text version is the one recorded.
  final Consent consent;
  final bool granted;
  final String languageCode;

  @override
  List<Object?> get props => [consent, granted, languageCode];
}

/// Records a change of one consent. A consent that cannot be withdrawn, and a
/// change that does not change the state, send nothing.
@lazySingleton
class SetConsentUseCase extends UseCase<Consent, SetConsentParams> {
  SetConsentUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  FutureEither<Consent> call(SetConsentParams params) async {
    final consent = params.consent;
    if (consent.granted == params.granted || !consent.withdrawable) {
      return Right(consent);
    }
    final result = await _repository.recordConsent(
      consent: consent,
      granted: params.granted,
      languageCode: params.languageCode,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(SettingsUseCaseEvent.failure('consent', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
