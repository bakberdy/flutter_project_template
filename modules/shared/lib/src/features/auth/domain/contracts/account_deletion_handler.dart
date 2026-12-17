/// Reacts to an account deletion that the user just requested (BRQ-01 A19).
///
/// The deletion flow cannot receive a callback through its path, so the client
/// app provides this handler (`RepositoryProvider`): it clears the session,
/// closes the flow and shows the deletion-pending state.
abstract interface class AccountDeletionHandler {
  /// Called once the deletion request succeeded; [dueOn] is when the account
  /// is deleted.
  Future<void> onDeletionRequested(DateTime dueOn);
}
