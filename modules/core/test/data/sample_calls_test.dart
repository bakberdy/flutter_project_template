import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calls are counted per operation', () async {
    final calls = SampleCalls();
    await calls.enter('a');
    await calls.enter('a');
    await calls.enter('b');
    expect(calls.calls('a'), 2);
    expect(calls.calls('b'), 1);
    expect(calls.totalCalls, 3);
  });

  test('a queued failure fails the next call only', () async {
    final calls = SampleCalls()..failNextOffline('a');
    await expectLater(calls.enter('a'), throwsA(isA<ApiException>()));
    await calls.enter('a');
    expect(calls.calls('a'), 2);
  });

  test('a held call waits until it is released', () async {
    final calls = SampleCalls()..hold('a');
    var done = false;
    final pending = calls.enter('a').then((_) => done = true);
    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse);
    calls.release('a');
    await pending;
    expect(done, isTrue);
  });

  test('reset forgets counts and queued failures', () async {
    final calls = SampleCalls()..failNextTimeout('a');
    calls.reset();
    await calls.enter('a');
    expect(calls.totalCalls, 1);
  });
}
