part of 'change_sign_in_detail_bloc.dart';

@freezed
sealed class ChangeSignInDetailEvent with _$ChangeSignInDetailEvent {
  /// "Continue in browser" was pressed on the page that shows the account
  /// [userId].
  const factory ChangeSignInDetailEvent.requested(
    SignInDetail detail, {
    required String? userId,
  }) = _Requested;
}
