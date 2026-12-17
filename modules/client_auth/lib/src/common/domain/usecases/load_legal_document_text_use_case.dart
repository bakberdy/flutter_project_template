import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class LoadLegalDocumentTextParams extends Equatable {
  const LoadLegalDocumentTextParams({
    required this.type,
    required this.languageCode,
  });

  /// Wire value of the contract's `LegalDocumentType`.
  final String type;
  final String languageCode;

  @override
  List<Object?> get props => [type, languageCode];
}

/// Loads the text of the current version of a legal document (BRQ-14 S2.1):
/// finds the current id of the type, then reads that document.
@lazySingleton
class LoadLegalDocumentTextUseCase
    extends UseCase<LegalDocumentText, LoadLegalDocumentTextParams> {
  LoadLegalDocumentTextUseCase(this._repository);

  final LegalDocumentTextRepository _repository;

  @override
  FutureEither<LegalDocumentText> call(
    LoadLegalDocumentTextParams params,
  ) async {
    final id = await _repository.currentDocumentId(
      type: params.type,
      languageCode: params.languageCode,
    );
    return id.fold(
      (failure) => Future.value(Left<Failure, LegalDocumentText>(failure)),
      (documentId) => _repository.document(
        documentId: documentId,
        languageCode: params.languageCode,
      ),
    );
  }
}
