import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('runs every hook; a failing or slow hook never blocks', () async {
    final ran = <String>[];
    final hooks = SignOutHooks(timeout: const Duration(milliseconds: 20))
      ..add(() async => ran.add('first'))
      ..add(() async => throw StateError('offline'))
      ..add(() => Future<void>.delayed(const Duration(seconds: 5)))
      ..add(() async => ran.add('last'));

    await hooks.run();

    expect(ran, ['first', 'last']);
  });

  test('a removed hook no longer runs', () async {
    var calls = 0;
    Future<void> hook() async => calls++;
    final hooks = SignOutHooks()
      ..add(hook)
      ..remove(hook);

    await hooks.run();

    expect(calls, 0);
  });
}
