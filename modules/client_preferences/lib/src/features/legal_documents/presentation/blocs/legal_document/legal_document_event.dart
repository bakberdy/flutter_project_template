part of 'legal_document_bloc.dart';

@freezed
sealed class LegalDocumentEvent with _$LegalDocumentEvent {
  /// The screen opened, or Retry.
  const factory LegalDocumentEvent.started({
    required String code,
    required String languageCode,
  }) = _Started;

  /// Retry after the first load failed.
  const factory LegalDocumentEvent.retried({
    required String code,
    required String languageCode,
  }) = _Retried;

  /// The reader picked another language of the same document.
  const factory LegalDocumentEvent.languageSelected(String languageCode) =
      _LanguageSelected;
}
