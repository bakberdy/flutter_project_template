part of 'public_profile_bloc.dart';

@freezed
sealed class PublicProfileEvent with _$PublicProfileEvent {
  /// The profile screen opened.
  const factory PublicProfileEvent.started() = PublicProfileStarted;

  /// Retry after a failure the person may recover from.
  const factory PublicProfileEvent.retried() = PublicProfileRetried;
}
