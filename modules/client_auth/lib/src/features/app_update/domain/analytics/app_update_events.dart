import 'package:core/core.dart';

/// Failures only, with type and source: never a version or a URL.
final class LoadAppUpdateUseCaseEvent extends AnalyticsEvent {
  const LoadAppUpdateUseCaseEvent({required super.name, super.properties});

  factory LoadAppUpdateUseCaseEvent.failure(Failure failure) =>
      LoadAppUpdateUseCaseEvent(
        name: 'app_update_load_usecase_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
