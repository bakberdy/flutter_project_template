part of 'registration_bloc.dart';

@freezed
sealed class RegistrationState with _$RegistrationState {
  const factory RegistrationState({
    /// The language of the latest load.
    String? languageCode,

    /// Loading of the documents and catalogs.
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// Retry after a failed load is running: the error stays on screen
    /// with its Retry button loading.
    @Default(false) bool retrying,

    /// Set once loaded.
    RegistrationData? data,

    /// C1 and C5 start unticked (BRQ-01 R9).
    @Default(false) bool c1Granted,
    @Default(false) bool c5Granted,

    /// A calendar date from the date field.
    DateTime? dateOfBirth,

    /// As typed.
    @Default('') String displayName,
    @Default(<String>{}) Set<String> interestIds,

    /// Preselected with the default city once loaded.
    String? cityId,

    /// Creation of the account.
    @Default(StateStatus.initial()) StateStatus submitStatus,
  }) = _RegistrationState;
}
