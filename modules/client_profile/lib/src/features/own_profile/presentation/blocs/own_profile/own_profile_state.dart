part of 'own_profile_bloc.dart';

@freezed
sealed class OwnProfileState with _$OwnProfileState {
  const factory OwnProfileState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The last profile loaded. A failed refresh keeps it on screen.
    OwnProfile? profile,

    /// The last failed load. Kept while a retry runs, so the error view stays
    /// on screen with Retry loading; cleared by a successful load.
    Failure? failure,
  }) = _OwnProfileState;
}
