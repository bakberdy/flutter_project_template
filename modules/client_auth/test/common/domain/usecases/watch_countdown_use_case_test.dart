import 'package:client_auth/src/common/domain/entities/countdown.dart';
import 'package:client_auth/src/common/domain/usecases/watch_countdown_use_case.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const watch = WatchCountdownUseCase();

  testWidgets('ticks every second and ends once it is over', (tester) async {
    final until = clock.now().add(const Duration(seconds: 2));
    final seen = <Countdown>[];
    var done = false;
    watch
        .connect(until)
        .listen(
          (result) => result.fold((_) {}, seen.add),
          onDone: () => done = true,
        );

    await tester.pump();
    expect(seen, [const Countdown(Duration(seconds: 2))]);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(seen.map((c) => c.remaining.inSeconds), [2, 1, 0]);
    expect(seen.last.isOver, isTrue);
    expect(done, isTrue);
  });

  test('a moment in the past is over at once', () {
    final now = clock.now();
    final countdown = Countdown.until(
      now.subtract(const Duration(hours: 1)),
      now: now,
    );

    expect(countdown.remaining, Duration.zero);
    expect(countdown.isOver, isTrue);
  });
}
