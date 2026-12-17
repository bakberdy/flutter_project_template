import 'dart:async';

import 'package:client_preferences/src/features/legal_documents/domain/analytics/legal_documents_events.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_upcoming.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class LoadLegalDocumentParams extends Equatable {
  const LoadLegalDocumentParams({
    required this.documentType,
    required this.documentId,
    required this.languageCode,
  });

  /// Wire value of the contract's `LegalDocumentType`.
  final String documentType;
  final String documentId;
  final String languageCode;

  @override
  List<Object?> get props => [documentType, documentId, languageCode];
}

/// Loads one version of a legal document (BRQ-14 S2.2) and, when that version
/// is in force, the announced next one (A3).
///
/// The notice is an extra: if it cannot be read, the document opens without
/// it. A saved document (A4) has none, the next version cannot be opened
/// without a connection.
@lazySingleton
class LoadLegalDocumentUseCase
    extends UseCase<LegalDocumentDetails, LoadLegalDocumentParams> {
  LoadLegalDocumentUseCase(this._repository);

  final LegalDocumentsRepository _repository;

  @override
  FutureEither<LegalDocumentDetails> call(
    LoadLegalDocumentParams params,
  ) async {
    final (result, list) = await (
      _repository.document(
        documentType: params.documentType,
        documentId: params.documentId,
        languageCode: params.languageCode,
      ),
      _repository.list(languageCode: params.languageCode),
    ).wait;
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          LegalDocumentsUseCaseEvent.failure('document', failure),
        ),
      ),
      (_) {},
    );
    return result.map(
      (details) => LegalDocumentDetails(
        document: details.document,
        isSaved: details.isSaved,
        upcoming: details.isSaved || !details.document.isEffective
            ? null
            : list.fold(
                (_) => null,
                (value) => _upcomingOf(details.document, value),
              ),
      ),
    );
  }

  static LegalDocumentUpcoming? _upcomingOf(
    LegalDocument document,
    LegalDocumentsList list,
  ) => list.documents
      .where((item) => item.documentType == document.documentType)
      .firstOrNull
      ?.upcoming;
}
