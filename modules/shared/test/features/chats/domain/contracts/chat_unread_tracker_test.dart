import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('ChatUnreadTracker', () {
    test('opening a chat lowers the total by what it held', () {
      final tracker = ChatUnreadTracker()
        ..setTotal(7)
        ..setCount('e-1', 3)
        ..setCount('e-1', 0);

      expect(tracker.total, 4);
      expect(tracker.countFor('e-1'), 0);
    });

    test('a count of an unknown chat leaves the total as it is', () {
      final tracker = ChatUnreadTracker()
        ..setTotal(5)
        ..setCount('e-1', 2);

      expect(tracker.total, 5);
    });

    test('the total never goes below zero; clear forgets everything', () {
      final tracker = ChatUnreadTracker()
        ..setTotal(1)
        ..setCount('e-1', 3)
        ..setCount('e-1', 0);
      expect(tracker.total, 0);

      tracker.clear();
      expect(tracker.countFor('e-1'), isNull);
    });
  });
}
