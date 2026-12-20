part of 'legal_documents_bloc.dart';

@freezed
sealed class LegalDocumentsState with _$LegalDocumentsState {
  const factory LegalDocumentsState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Retry. While it loads the error stays on screen.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,

    /// The documents shown; null until loaded.
    LegalDocumentsList? list,
  }) = _LegalDocumentsState;
}
