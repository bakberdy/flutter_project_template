import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SampleBehavior behavior;

  setUp(() => behavior = SampleBehavior());

  test('counts the calls of an operation', () async {
    await behavior.enter('a');
    await behavior.enter('a');
    await behavior.enter('b');

    expect(behavior.calls('a'), 2);
    expect(behavior.calls('b'), 1);
    expect(behavior.calls('c'), 0);
  });

  test('a queued failure is thrown once per queued entry', () async {
    final error = Exception('boom');
    behavior.failNext('a', error, times: 2);

    await expectLater(behavior.enter('a'), throwsA(error));
    await expectLater(behavior.enter('a'), throwsA(error));
    await behavior.enter('a');
  });

  test('a failure of one operation leaves the others alone', () async {
    behavior.failNext('a', Exception('boom'));

    await behavior.enter('b');
  });

  test('offline fails every operation as a lost connection', () async {
    behavior.offline = true;

    await expectLater(
      behavior.enter('a'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.type,
          'type',
          ApiExceptionType.connectionError,
        ),
      ),
    );
  });

  test('a held operation waits until it is released', () async {
    behavior.hold('a');
    var done = false;
    final pending = behavior.enter('a').then((_) => done = true);

    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse);

    behavior.release('a');
    await pending;
    expect(done, isTrue);
  });

  test('reset releases holds and forgets calls and failures', () async {
    behavior
      ..hold('a')
      ..failNext('b', Exception('boom'));
    final pending = behavior.enter('a');
    await behavior.enter('c');

    behavior.reset();
    await pending;
    await behavior.enter('b');

    expect(behavior.calls('c'), 0);
  });
}
