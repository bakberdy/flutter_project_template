part of 'registration_bloc.dart';

@freezed
sealed class RegistrationState with _$RegistrationState {
  const factory RegistrationState({
    /// The language of the latest load.
    String? languageCode,

    /// Loading of the consents.
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// Retry after a failed load is running: the error stays on screen
    /// with its Retry button loading.
    @Default(false) bool retrying,

    /// Set once loaded.
    RegistrationData? data,

    /// The ids of the ticked consents; all start unticked.
    @Default({}) Set<String> grantedIds,

    /// As typed.
    @Default('') String displayName,

    /// Creation of the account.
    @Default(StateStatus.initial()) StateStatus submitStatus,
  }) = _RegistrationState;
}
