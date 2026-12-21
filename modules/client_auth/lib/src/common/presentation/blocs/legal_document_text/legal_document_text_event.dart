part of 'legal_document_text_bloc.dart';

@freezed
sealed class LegalDocumentTextEvent with _$LegalDocumentTextEvent {
  /// The sheet opened.
  const factory LegalDocumentTextEvent.started({
    required String documentId,
    required String languageCode,
  }) = _Started;
}
