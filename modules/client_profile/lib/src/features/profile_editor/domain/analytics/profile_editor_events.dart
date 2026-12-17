import 'package:core/core.dart';

/// Failures only, with type and source: never a name or a profile value
/// (BRQ-14 anonymous analytics).
final class ProfileEditorUseCaseEvent extends AnalyticsEvent {
  const ProfileEditorUseCaseEvent({required super.name, super.properties});

  factory ProfileEditorUseCaseEvent.loadFailure(Failure failure) =>
      ProfileEditorUseCaseEvent._failure(
        'profile_editor_load_failure',
        failure,
      );

  factory ProfileEditorUseCaseEvent.saveFailure(Failure failure) =>
      ProfileEditorUseCaseEvent._failure(
        'profile_editor_save_failure',
        failure,
      );

  factory ProfileEditorUseCaseEvent._failure(String name, Failure failure) =>
      ProfileEditorUseCaseEvent(
        name: name,
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
