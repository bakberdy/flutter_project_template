part of 'own_profile_bloc.dart';

@freezed
sealed class OwnProfileEvent with _$OwnProfileEvent {
  /// The Profile tab opened.
  const factory OwnProfileEvent.started() = OwnProfileStarted;

  /// Retry after a failure, or pull to refresh.
  const factory OwnProfileEvent.retried() = OwnProfileRetried;

  /// The interface language changed (BRQ-14 AC2): the city, the interests
  /// and the reasons load again in it.
  const factory OwnProfileEvent.languageChanged() = OwnProfileLanguageChanged;
}
