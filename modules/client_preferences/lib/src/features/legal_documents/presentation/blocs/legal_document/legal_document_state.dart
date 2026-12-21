part of 'legal_document_bloc.dart';

@freezed
sealed class LegalDocumentState with _$LegalDocumentState {
  const factory LegalDocumentState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Retry after the first load failed. While it loads the error stays on
    /// screen.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,

    /// The document shown; null until loaded.
    LegalDocumentDetails? details,

    /// The language being loaded after the reader picked it.
    String? loadingLanguage,

    /// The language whose chip is selected: the one being loaded, else the
    /// one of the document shown.
    String? selectedLanguage,

    /// The last failed change of the language: the document shown stays.
    /// [failureSerial] tells a new failure from the same one.
    Failure? languageFailure,
    @Default(0) int failureSerial,
  }) = _LegalDocumentState;
}
