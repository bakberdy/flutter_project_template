import 'package:core/core.dart';

/// Failures only, with type and source: never a user id, a name or a profile
/// value (BRQ-14 anonymous analytics).
final class GetPublicProfileUseCaseEvent extends AnalyticsEvent {
  const GetPublicProfileUseCaseEvent({required super.name, super.properties});

  factory GetPublicProfileUseCaseEvent.failure(Failure failure) =>
      GetPublicProfileUseCaseEvent(
        name: 'public_profile_get_usecase_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
