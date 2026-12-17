part of 'legal_documents_bloc.dart';

@freezed
sealed class LegalDocumentsState with _$LegalDocumentsState {
  const factory LegalDocumentsState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The last failed load. Kept while a retry runs, so the error view stays
    /// on screen with Retry loading; cleared by a successful load.
    Failure? failure,

    /// The documents shown; null until loaded.
    LegalDocumentsList? list,
  }) = _LegalDocumentsState;
}
