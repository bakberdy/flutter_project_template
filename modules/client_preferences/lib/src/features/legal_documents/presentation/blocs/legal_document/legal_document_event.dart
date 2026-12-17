part of 'legal_document_bloc.dart';

@freezed
sealed class LegalDocumentEvent with _$LegalDocumentEvent {
  /// The screen opened, or Retry.
  const factory LegalDocumentEvent.started({
    required String documentType,
    required String documentId,
    required String languageCode,
  }) = _Started;

  /// The reader picked another language of the same version.
  const factory LegalDocumentEvent.languageSelected(
    LegalDocumentTranslation translation,
  ) = _LanguageSelected;
}
