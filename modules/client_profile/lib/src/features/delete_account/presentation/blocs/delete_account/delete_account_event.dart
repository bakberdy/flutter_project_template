part of 'delete_account_bloc.dart';

@freezed
sealed class DeleteAccountEvent with _$DeleteAccountEvent {
  /// The screen opened or Retry was tapped.
  const factory DeleteAccountEvent.started() = _Started;

  /// The user confirmed in the Dialog.
  const factory DeleteAccountEvent.confirmed() = _Confirmed;
}
