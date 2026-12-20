import 'dart:async';

import 'package:client_preferences/src/features/legal_documents/domain/analytics/legal_documents_events.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class LoadLegalDocumentParams extends Equatable {
  const LoadLegalDocumentParams({
    required this.code,
    required this.languageCode,
    this.shown,
  });

  final String code;
  final String languageCode;

  /// The document on screen. Asking for its own language again returns it
  /// without a request.
  final LegalDocumentDetails? shown;

  @override
  List<Object?> get props => [code, languageCode, shown];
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
    final shown = params.shown;
    if (shown != null && shown.document.language == params.languageCode) {
      return Right(shown);
    }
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
