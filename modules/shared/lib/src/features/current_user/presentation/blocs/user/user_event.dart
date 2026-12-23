part of 'user_bloc.dart';

/// Loads the user or ends the session: a new one replaces the one running.
sealed class UserSessionEvent implements UserEvent {}

/// Changes the restriction of the account: one after another.
sealed class UserRestrictionEvent implements UserEvent {}

@Freezed(copyWith: false)
sealed class UserEvent with _$UserEvent {
  /// Load the user (again).
  @Implements<UserSessionEvent>()
  const factory UserEvent.refreshRequested() = UserRefreshRequested;

  /// The person signed out: a running load is cancelled.
  @Implements<UserSessionEvent>()
  const factory UserEvent.signedOut() = UserSignedOut;

  /// The API layer reported the state of the account.
  @Implements<UserRestrictionEvent>()
  const factory UserEvent.accountStateReported(AccountStateReport report) =
      UserAccountStateReported;

  /// The reported restriction says nothing about the account any more: the
  /// session ended, someone signed in, or the account is being deleted.
  @Implements<UserRestrictionEvent>()
  const factory UserEvent.restrictionEnded() = UserRestrictionEnded;
}
