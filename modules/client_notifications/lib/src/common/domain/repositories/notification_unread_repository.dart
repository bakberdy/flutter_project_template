/// The unread items of the notification center, for the Notifications tab
/// badge. The notifications module feeds it; the badge widget listens. The
/// count is exact; the badge widget shows "99+" above 99. It lives in memory,
/// does no I/O and cannot fail, so it keeps plain return types.
abstract interface class NotificationUnreadRepository {
  /// The unread count now.
  int get count;

  /// Every later change of [count].
  Stream<int> get changes;

  /// Replaces the count; a negative count is zero.
  void setCount(int count);

  /// Forgets the count, on sign-out.
  void clear();
}
