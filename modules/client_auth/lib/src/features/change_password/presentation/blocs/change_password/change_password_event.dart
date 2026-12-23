part of 'change_password_bloc.dart';

@freezed
sealed class ChangePasswordEvent with _$ChangePasswordEvent {
  /// "Continue in browser" was pressed on the page that shows the account
  /// [userId].
  const factory ChangePasswordEvent.requested({required String? userId}) =
      _Requested;
}
