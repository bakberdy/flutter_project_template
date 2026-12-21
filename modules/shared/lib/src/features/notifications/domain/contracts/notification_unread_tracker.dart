import 'dart:async';

/// The unread items of the notification center, for the Notifications tab
/// badge. The notifications module feeds it; the client app listens. The
/// count is exact; the badge widget shows "99+" above 99.
class NotificationUnreadTracker {
  final _changes = StreamController<int>.broadcast();
  int _count = 0;

  int get count => _count;

  /// Every later change of [count].
  Stream<int> get changes => _changes.stream;

  void setCount(int count) {
    final next = count < 0 ? 0 : count;
    if (next == _count) return;
    _count = next;
    _changes.add(next);
  }

  /// Forgets the count, on sign-out.
  void clear() => setCount(0);
}
