part of 'registration_bloc.dart';

@freezed
sealed class RegistrationState with _$RegistrationState {
  const factory RegistrationState({
    /// The language of the latest load.
    String? languageCode,

    /// Loading of the documents.
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// Retry after a failed load is running: the error stays on screen
    /// with its Retry button loading.
    @Default(false) bool retrying,

    /// Set once loaded.
    RegistrationData? data,

    /// C1 and C5 start unticked.
    @Default(false) bool c1Granted,
    @Default(false) bool c5Granted,

    /// As typed.
    @Default('') String displayName,

    /// Creation of the account.
    @Default(StateStatus.initial()) StateStatus submitStatus,
  }) = _RegistrationState;
}
