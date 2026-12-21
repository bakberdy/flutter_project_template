part of 'registration_bloc.dart';

@freezed
sealed class RegistrationState with _$RegistrationState {
  const factory RegistrationState({
    /// Loading of the consents. An error keeps its failure while Retry runs.
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// The consents and the ticked ones; set once loaded.
    RegistrationData? data,

    /// The display name as typed; invalid with the failure of a refused
    /// name.
    @Default(FieldState<String>(value: '')) FieldState<String> name,

    /// Creation of the account: the status of the profile step.
    @Default(StateStatus.initial()) StateStatus submitStatus,

    /// Retry on the load error.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,

    /// Continue on the consents step: enabled once every required consent
    /// is ticked.
    @Default(ButtonStatus.disabled) ButtonStatus continueButton,

    /// Create the account: enabled once the consents are loaded, disabled
    /// once the account is created.
    @Default(ButtonStatus.disabled) ButtonStatus submitButton,
  }) = _RegistrationState;
}
