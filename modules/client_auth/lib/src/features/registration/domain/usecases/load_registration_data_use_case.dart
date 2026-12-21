import 'dart:async';

import 'package:client_auth/src/features/registration/domain/analytics/registration_events.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class LoadRegistrationDataParams extends Equatable {
  const LoadRegistrationDataParams({
    required this.languageCode,
    this.grantedIds = const {},
  });

  /// The interface language: `ru`, `kk` or `en`.
  final String languageCode;

  /// The consents ticked so far; those the loaded documents still ask for
  /// stay ticked.
  final Set<String> grantedIds;

  @override
  List<Object?> get props => [languageCode, grantedIds];
}

/// Loads what the registration shows: the current consents in the interface
/// language, with the ones ticked so far.
@lazySingleton
class LoadRegistrationDataUseCase
    extends UseCase<RegistrationData, LoadRegistrationDataParams> {
  LoadRegistrationDataUseCase(this._legalDocuments);

  final LegalDocumentsRepository _legalDocuments;

  @override
  FutureEither<RegistrationData> call(LoadRegistrationDataParams params) async {
    final result = await _legalDocuments.currentConsents(
      languageCode: params.languageCode,
    );
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(LoadRegistrationDataUseCaseEvent.failure(failure)),
        );
        return Left<Failure, RegistrationData>(failure);
      },
      (consents) => Right(
        RegistrationData(
          consents: consents,
          grantedIds: {
            for (final consent in consents)
              if (params.grantedIds.contains(consent.id)) consent.id,
          },
        ),
      ),
    );
  }
}
