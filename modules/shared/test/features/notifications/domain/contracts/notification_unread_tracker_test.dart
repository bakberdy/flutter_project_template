import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('reports each change of the count once, never below zero', () async {
    final tracker = NotificationUnreadTracker();
    final changes = <int>[];
    tracker.changes.listen(changes.add);

    tracker
      ..setCount(3)
      ..setCount(3)
      ..setCount(-2)
      ..clear();
    await Future<void>.delayed(Duration.zero);

    expect(tracker.count, 0);
    expect(changes, [3, 0]);
  });
}
