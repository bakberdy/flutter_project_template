part of 'delete_account_bloc.dart';

@freezed
sealed class DeleteAccountEvent with _$DeleteAccountEvent {
  /// The screen opened.
  const factory DeleteAccountEvent.started() = _Started;

  /// Retry after the consequences failed to load.
  const factory DeleteAccountEvent.retried() = _Retried;

  /// The user confirmed in the Dialog.
  const factory DeleteAccountEvent.confirmed() = _Confirmed;
}
