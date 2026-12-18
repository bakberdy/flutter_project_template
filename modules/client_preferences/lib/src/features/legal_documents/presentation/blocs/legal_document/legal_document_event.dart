part of 'legal_document_bloc.dart';

@freezed
sealed class LegalDocumentEvent with _$LegalDocumentEvent {
  /// The screen opened, or Retry.
  const factory LegalDocumentEvent.started({
    required String code,
    required String languageCode,
  }) = _Started;

  /// The reader picked another language of the same document.
  const factory LegalDocumentEvent.languageSelected(String languageCode) =
      _LanguageSelected;
}
