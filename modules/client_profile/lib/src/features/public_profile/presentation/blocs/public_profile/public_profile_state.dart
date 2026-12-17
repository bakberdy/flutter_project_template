part of 'public_profile_bloc.dart';

@freezed
sealed class PublicProfileState with _$PublicProfileState {
  const factory PublicProfileState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Set only with a successful load.
    PublicProfile? profile,

    /// The last failed load. Kept while a retry runs, so the error view stays
    /// on screen with Retry loading; cleared by a successful load.
    Failure? failure,
  }) = _PublicProfileState;
}
