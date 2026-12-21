part of 'legal_document_text_bloc.dart';

@freezed
sealed class LegalDocumentTextState with _$LegalDocumentTextState {
  const factory LegalDocumentTextState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The loaded text; null until loaded or when the load failed (the sheet
    /// then shows the error of [status]).
    LegalDocumentText? text,
  }) = _LegalDocumentTextState;
}
