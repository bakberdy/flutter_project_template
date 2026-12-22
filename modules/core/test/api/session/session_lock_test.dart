import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SessionLock lock;

  setUp(() => lock = SessionLock());

  test('completes with the result of the action', () async {
    expect(await lock.run(() async => 7), 7);
  });

  test('an action waits until the one before has ended', () async {
    final first = Completer<void>();
    final order = <String>[];

    final one = lock.run(() async {
      order.add('first starts');
      await first.future;
      order.add('first ends');
    });
    final two = lock.run(() async => order.add('second'));
    await pumpEventQueue();
    expect(order, ['first starts']);

    first.complete();
    await Future.wait([one, two]);

    expect(order, ['first starts', 'first ends', 'second']);
  });

  test('a failed action fails alone: the next one still runs', () async {
    final failed = lock.run<void>(() async => throw StateError('refused'));
    final next = lock.run(() async => 'next');

    await expectLater(failed, throwsStateError);
    expect(await next, 'next');
  });
}
