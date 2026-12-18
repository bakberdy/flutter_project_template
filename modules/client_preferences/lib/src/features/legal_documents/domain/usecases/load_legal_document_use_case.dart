import 'dart:async';

import 'package:client_preferences/src/features/legal_documents/domain/analytics/legal_documents_events.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class LoadLegalDocumentParams extends Equatable {
  const LoadLegalDocumentParams({
    required this.code,
    required this.languageCode,
  });

  final String code;
  final String languageCode;

  @override
  List<Object?> get props => [code, languageCode];
}

/// Loads one legal document in one language. A failure is tracked once,
/// without the document.
@lazySingleton
class LoadLegalDocumentUseCase
    extends UseCase<LegalDocumentDetails, LoadLegalDocumentParams> {
  LoadLegalDocumentUseCase(this._repository);

  final LegalDocumentsRepository _repository;

  @override
  FutureEither<LegalDocumentDetails> call(
    LoadLegalDocumentParams params,
  ) async {
    final result = await _repository.document(
      code: params.code,
      languageCode: params.languageCode,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          LegalDocumentsUseCaseEvent.failure('document', failure),
        ),
      ),
      (_) {},
    );
    return result;
  }
}
