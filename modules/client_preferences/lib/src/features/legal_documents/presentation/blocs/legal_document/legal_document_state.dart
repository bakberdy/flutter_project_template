part of 'legal_document_bloc.dart';

@freezed
sealed class LegalDocumentState with _$LegalDocumentState {
  const factory LegalDocumentState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The last failed first load. Kept while a retry runs, so the error view
    /// stays on screen with Retry loading; cleared by a successful load.
    Failure? failure,

    /// The document shown; null until loaded.
    LegalDocumentDetails? details,

    /// The language being loaded after the reader picked it.
    String? loadingLanguage,

    /// The last failed change of the language: the document shown stays.
    /// [failureSerial] tells a new failure from the same one.
    Failure? languageFailure,
    @Default(0) int failureSerial,
  }) = _LegalDocumentState;
}
