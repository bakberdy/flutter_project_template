import 'dart:async';

import 'package:client_preferences/src/common/domain/entities/consent.dart';
import 'package:client_preferences/src/features/consents/domain/analytics/consents_events.dart';
import 'package:client_preferences/src/features/consents/domain/entities/consent_choices.dart';
import 'package:client_preferences/src/features/consents/domain/repositories/consents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class SetConsentParams extends Equatable {
  const SetConsentParams({
    required this.consents,
    required this.code,
    required this.granted,
    required this.languageCode,
  });

  /// The consents as shown: the text version of the changed one is the one
  /// recorded.
  final List<Consent> consents;

  /// The code of the consent that changed.
  final String code;
  final bool granted;
  final String languageCode;

  @override
  List<Object?> get props => [consents, code, granted, languageCode];
}

/// Records a change of one consent and returns the consents with it and
/// their buttons. An
/// unknown code, a consent that cannot be withdrawn and a change that does
/// not change the state send nothing.
@lazySingleton
class SetConsentUseCase extends UseCase<ConsentChoices, SetConsentParams> {
  SetConsentUseCase(this._repository);

  final ConsentsRepository _repository;

  @override
  FutureEither<ConsentChoices> call(SetConsentParams params) async {
    final consent = params.consents
        .where((consent) => consent.code == params.code)
        .firstOrNull;
    if (consent == null ||
        consent.granted == params.granted ||
        !consent.withdrawable) {
      return Right(ConsentChoices.of(params.consents));
    }
    final result = await _repository.recordConsent(
      consent: consent,
      granted: params.granted,
      languageCode: params.languageCode,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(ConsentsUseCaseEvent.failure('consent', failure)),
      ),
      (_) {},
    );
    return result.map(
      (saved) => ConsentChoices.of([
        for (final consent in params.consents)
          if (consent.code == saved.code) saved else consent,
      ]),
    );
  }
}
