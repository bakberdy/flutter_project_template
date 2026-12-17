import 'package:flutter/foundation.dart';

/// The unread chat messages of the signed-in user (BRQ-09 R8, AC11, AC12;
/// BRQ-08 R7), shared by the My events tab badge, the chat entry of the
/// event page and the chat itself, so every place shows the same number.
///
/// The chat module feeds it (the server's badge, the read marker, the
/// `unread_changed` frames); other modules only listen. Counts are exact;
// ignore: comment_references
/// [badgeLabel] caps the display at "99+".
class ChatUnreadTracker extends ChangeNotifier {
  final Map<String, int> _byEvent = {};
  int _total = 0;

  /// The total over all events of the user (`plans_get_badge`).
  int get total => _total;

  /// The count of one event's chat, or null while it is not known.
  int? countFor(String eventId) => _byEvent[eventId];

  /// Sets the total from the server's badge.
  void setTotal(int total) {
    if (total == _total) return;
    _total = total < 0 ? 0 : total;
    notifyListeners();
  }

  /// Sets the count of one chat. The total follows by the difference to the
  /// count known before, so opening a chat lowers the tab total at once.
  void setCount(String eventId, int count) {
    final next = count < 0 ? 0 : count;
    final previous = _byEvent[eventId];
    if (previous == next) return;
    _byEvent[eventId] = next;
    if (previous != null) {
      final adjusted = _total - previous + next;
      _total = adjusted < 0 ? 0 : adjusted;
    }
    notifyListeners();
  }

  /// Forgets everything, on sign-out.
  void clear() {
    if (_byEvent.isEmpty && _total == 0) return;
    _byEvent.clear();
    _total = 0;
    notifyListeners();
  }
}
