import 'package:flutter/foundation.dart';

/// The unread items of the notification center, for the Notifications tab
/// badge (BRQ-10 R6, AC17): without N9 chat items, which the My events badge
/// counts. The notifications module feeds it; the client app listens. The
/// count is exact; the badge widget shows "99+" above 99.
class NotificationUnreadTracker extends ChangeNotifier {
  int _count = 0;

  int get count => _count;

  void setCount(int count) {
    final next = count < 0 ? 0 : count;
    if (next == _count) return;
    _count = next;
    notifyListeners();
  }

  /// Forgets the count, on sign-out.
  void clear() => setCount(0);
}
