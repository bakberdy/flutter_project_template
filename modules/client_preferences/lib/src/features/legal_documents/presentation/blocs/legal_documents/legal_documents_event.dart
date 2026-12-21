part of 'legal_documents_bloc.dart';

@freezed
sealed class LegalDocumentsEvent with _$LegalDocumentsEvent {
  /// The screen opened, or Retry.
  const factory LegalDocumentsEvent.started({required String languageCode}) =
      _Started;

  /// Retry after a failure.
  const factory LegalDocumentsEvent.retried({required String languageCode}) =
      _Retried;
}
