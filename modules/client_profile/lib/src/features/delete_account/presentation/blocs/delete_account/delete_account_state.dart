part of 'delete_account_bloc.dart';

@freezed
sealed class DeleteAccountState with _$DeleteAccountState {
  const factory DeleteAccountState({
    /// Why the account is deleted (`consentWithdrawn` records the withdrawal
    /// of consent).
    required DeletionReason reason,

    /// The screen: loading the consequences, or the last failure of the
    /// load or of the request.
    @Default(StateStatus.initial()) StateStatus status,

    /// The consequences; null until loaded.
    DeletionPreview? preview,

    /// Retry after a failed load. While it loads the error stays on screen.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,

    /// "Delete" in the confirmation: enabled once the consequences are
    /// loaded, loading while the request runs, disabled once it went through.
    @Default(ButtonStatus.disabled) ButtonStatus deleteButton,

    /// The cancel button of the confirmation sheet: disabled while the
    /// deletion is requested.
    @Default(ButtonStatus.enabled) ButtonStatus cancelButton,

    /// Set once the deletion is requested: the latest date of erasure.
    DeletionRequested? requested,
  }) = _DeleteAccountState;
}
