import 'package:core/core.dart';

/// Failures only, with type and source: never a time or a window.
final class LoadMaintenanceUseCaseEvent extends AnalyticsEvent {
  const LoadMaintenanceUseCaseEvent({required super.name, super.properties});

  factory LoadMaintenanceUseCaseEvent.failure(Failure failure) =>
      LoadMaintenanceUseCaseEvent(
        name: 'maintenance_load_usecase_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
