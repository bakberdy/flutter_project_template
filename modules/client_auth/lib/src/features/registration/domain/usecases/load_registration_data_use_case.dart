import 'dart:async';

import 'package:client_auth/src/features/registration/domain/analytics/registration_events.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Loads what the registration shows: the current consents in the interface
/// language [String] (`ru`, `kk` or `en`).
@lazySingleton
class LoadRegistrationDataUseCase extends UseCase<RegistrationData, String> {
  LoadRegistrationDataUseCase(this._legalDocuments);

  final LegalDocumentsRepository _legalDocuments;

  @override
  FutureEither<RegistrationData> call(String params) async {
    final result = await _legalDocuments.currentConsents(languageCode: params);
    return result.fold((failure) {
      unawaited(
        Analytics.track(LoadRegistrationDataUseCaseEvent.failure(failure)),
      );
      return Left<Failure, RegistrationData>(failure);
    }, (consents) => Right(RegistrationData(consents: consents)));
  }
}
