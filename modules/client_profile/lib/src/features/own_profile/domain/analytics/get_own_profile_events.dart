import 'package:core/core.dart';

/// Failures only, with type and source: never a name or a profile value
/// (BRQ-14 anonymous analytics).
final class GetOwnProfileUseCaseEvent extends AnalyticsEvent {
  const GetOwnProfileUseCaseEvent({required super.name, super.properties});

  factory GetOwnProfileUseCaseEvent.failure(Failure failure) =>
      GetOwnProfileUseCaseEvent(
        name: 'own_profile_get_usecase_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
