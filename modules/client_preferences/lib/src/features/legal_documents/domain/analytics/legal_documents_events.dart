import 'package:core/core.dart';

/// Failures only, with type and source: never which document was read
/// (BRQ-14 anonymous analytics).
final class LegalDocumentsUseCaseEvent extends AnalyticsEvent {
  const LegalDocumentsUseCaseEvent({required super.name, super.properties});

  factory LegalDocumentsUseCaseEvent.failure(
    String operation,
    Failure failure,
  ) => LegalDocumentsUseCaseEvent(
    name: 'legal_documents_${operation}_failure',
    properties: {
      AnalyticsPropertyKeys.failureType: failure.details?.type.name,
      AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
      AnalyticsPropertyKeys.failureSource: failure.source,
    },
  );
}
