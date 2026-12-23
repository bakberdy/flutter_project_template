part of 'session_bloc.dart';

@Freezed(copyWith: false)
sealed class SessionEvent with _$SessionEvent {
  /// The API layer reported that the session ended. [userId] is the shown
  /// user, null for a guest; [canShow] tells that a screen can show a prompt,
  /// and [guestKnown] that the app already knows nobody is signed in.
  const factory SessionEvent.ended({
    required SessionEndReason reason,
    required String? userId,
    required bool canShow,
    @Default(false) bool guestKnown,
  }) = SessionEnded;

  /// The person answered the "Sign in" dialog.
  const factory SessionEvent.promptAnswered({required bool signIn}) =
      SessionPromptAnswered;

  /// A popup or a notice of the session is over.
  const factory SessionEvent.noticeAcknowledged() = SessionNoticeAcknowledged;

  /// A flow of the session is closed.
  const factory SessionEvent.flowClosed() = SessionFlowClosed;

  /// `/sign-in` is on the root stack while the person signs in again.
  const factory SessionEvent.flowSeen() = SessionFlowSeen;

  /// The push of `/sign-in` ended.
  const factory SessionEvent.signInPushEnded() = SessionSignInPushEnded;

  /// The person signed in or registered.
  const factory SessionEvent.signedIn() = SessionSignedIn;

  /// The shown user changed.
  const factory SessionEvent.userChanged({
    required String? userId,
    required SessionUserLoad load,
  }) = SessionUserChanged;

  /// The load of the user the session asked for ended.
  const factory SessionEvent.userReloaded({
    required String? userId,
    required SessionUserLoad load,
  }) = SessionUserReloaded;

  /// The API layer reported the state of the account.
  const factory SessionEvent.accountStateReported({
    required AccountStateReport report,
    required bool userShown,
    required bool userLoading,
    AccountRestriction? shownRestriction,
  }) = SessionAccountStateReported;

  /// The account deletion was requested; [dueOn] is when it is erased.
  const factory SessionEvent.deletionRequested({required DateTime dueOn}) =
      SessionDeletionRequested;
}
