import 'package:core/core.dart';

/// Failures only, with type and source: never a file, a name or a URL
/// (BRQ-14 anonymous analytics).
final class ProfilePhotosUseCaseEvent extends AnalyticsEvent {
  const ProfilePhotosUseCaseEvent({required super.name, super.properties});

  factory ProfilePhotosUseCaseEvent.failure(
    String operation,
    Failure failure,
  ) => ProfilePhotosUseCaseEvent(
    name: 'profile_photos_${operation}_failure',
    properties: {
      AnalyticsPropertyKeys.failureType: failure.details?.type.name,
      AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
      AnalyticsPropertyKeys.failureSource: failure.source,
    },
  );
}
