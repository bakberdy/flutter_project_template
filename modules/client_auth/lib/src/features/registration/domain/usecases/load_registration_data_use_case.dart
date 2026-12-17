import 'dart:async';

import 'package:client_auth/src/features/registration/domain/analytics/registration_events.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_documents.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Loads what the registration shows: the current legal documents in the
/// interface language [String] (`ru`, `kk` or `en`). Without a current
/// version of every consent document the registration cannot be sent, so
/// that is an [InvalidResponseFailure].
@lazySingleton
class LoadRegistrationDataUseCase extends UseCase<RegistrationData, String> {
  LoadRegistrationDataUseCase(this._legalDocuments);

  final LegalDocumentsRepository _legalDocuments;

  @override
  FutureEither<RegistrationData> call(String params) async {
    final result = await _legalDocuments.currentDocuments(languageCode: params);
    return result.fold(_failed, (documents) {
      final complete = RegistrationDocuments.allTypes.every(
        (type) => documents.any((document) => document.type == type),
      );
      if (!complete) {
        return _failed(InvalidResponseFailure(source: '$runtimeType'));
      }
      return Right(RegistrationData(documents: documents));
    });
  }

  Either<Failure, RegistrationData> _failed(Failure failure) {
    unawaited(
      Analytics.track(LoadRegistrationDataUseCaseEvent.failure(failure)),
    );
    return Left(failure);
  }
}
