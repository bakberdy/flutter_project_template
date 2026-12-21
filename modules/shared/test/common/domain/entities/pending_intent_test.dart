import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('PendingIntent', () {
    test('compares by value', () {
      expect(
        const PendingDestination.tab(ClientMainTab.profile),
        const PendingDestination.tab(ClientMainTab.profile),
      );
      expect(
        const PendingDestination.tab(ClientMainTab.profile),
        isNot(const PendingDestination.tab(ClientMainTab.home)),
      );
      expect(
        const PendingAction(type: 'join_event', argument: 'e'),
        isNot(const PendingAction(type: 'join_event')),
      );
    });
  });
}
