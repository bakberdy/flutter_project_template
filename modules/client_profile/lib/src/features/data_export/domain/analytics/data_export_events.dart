import 'package:core/core.dart';

/// Failures only, with type and source: never an id or a date (BRQ-14
/// anonymous analytics).
final class DataExportUseCaseEvent extends AnalyticsEvent {
  const DataExportUseCaseEvent({required super.name, super.properties});

  factory DataExportUseCaseEvent.failure(String operation, Failure failure) =>
      DataExportUseCaseEvent(
        name: 'data_export_${operation}_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
