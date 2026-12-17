part of 'user_profile_bloc.dart';

@freezed
sealed class UserProfileState with _$UserProfileState {
  const factory UserProfileState({
    AppInfo? appInfo,
    @Default(false) bool showAppBuildDetails,
    @Default(StateStatus.initial()) StateStatus status,
  }) = _UserProfileState;
}
