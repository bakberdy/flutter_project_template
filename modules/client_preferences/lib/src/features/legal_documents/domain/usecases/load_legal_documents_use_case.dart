import 'dart:async';

import 'package:client_preferences/src/features/legal_documents/domain/analytics/legal_documents_events.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads every legal document in force in the given interface language.
@lazySingleton
class LoadLegalDocumentsUseCase extends UseCase<LegalDocumentsList, String> {
  LoadLegalDocumentsUseCase(this._repository);

  final LegalDocumentsRepository _repository;

  @override
  FutureEither<LegalDocumentsList> call(String languageCode) async {
    final result = await _repository.list(languageCode: languageCode);
    result.fold(
      (failure) => unawaited(
        Analytics.track(LegalDocumentsUseCaseEvent.failure('list', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
