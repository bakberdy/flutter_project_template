import 'dart:async';

import 'package:client_auth/src/common/domain/entities/countdown.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Counts down to a moment by the clock, one step a second.
@lazySingleton
class WatchCountdownUseCase implements ObservableUseCase<Countdown, DateTime> {
  const WatchCountdownUseCase();

  /// The time left until [until], every second; it ends once it is over.
  /// Cancelling the subscription stops the clock.
  @override
  StreamEither<Countdown> connect(DateTime until) =>
      _ticks(until).map(Right<Failure, Countdown>.new);

  // The listener's cancel stops the clock.
  @override
  Future<void> disconnect() async {}

  Stream<Countdown> _ticks(DateTime until) {
    Timer? timer;
    late final StreamController<Countdown> controller;
    void tick() {
      final countdown = Countdown.until(until, now: clock.now());
      controller.add(countdown);
      if (countdown.isOver) {
        timer?.cancel();
        unawaited(controller.close());
      }
    }

    controller = StreamController<Countdown>(
      onListen: () {
        tick();
        if (controller.isClosed) return;
        timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
      },
      onCancel: () => timer?.cancel(),
    );
    return controller.stream;
  }
}
