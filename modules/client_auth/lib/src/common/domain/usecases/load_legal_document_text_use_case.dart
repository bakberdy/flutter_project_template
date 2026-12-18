import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class LoadLegalDocumentTextParams extends Equatable {
  const LoadLegalDocumentTextParams({
    required this.documentId,
    required this.languageCode,
  });

  /// The id of the consent the document belongs to.
  final String documentId;
  final String languageCode;

  @override
  List<Object?> get props => [documentId, languageCode];
}

/// Loads the text of the current version of a consent document.
@lazySingleton
class LoadLegalDocumentTextUseCase
    extends UseCase<LegalDocumentText, LoadLegalDocumentTextParams> {
  LoadLegalDocumentTextUseCase(this._repository);

  final LegalDocumentTextRepository _repository;

  @override
  FutureEither<LegalDocumentText> call(LoadLegalDocumentTextParams params) =>
      _repository.document(
        documentId: params.documentId,
        languageCode: params.languageCode,
      );
}
