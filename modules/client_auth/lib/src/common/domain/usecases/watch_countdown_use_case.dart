import 'dart:async';

import 'package:client_auth/src/common/domain/entities/countdown.dart';
import 'package:clock/clock.dart';
import 'package:injectable/injectable.dart';

/// Counts down to a moment by the clock, one step a second.
@lazySingleton
class WatchCountdownUseCase {
  const WatchCountdownUseCase();

  /// The time left until [until] now.
  Countdown at(DateTime until) {
    final remaining = until.difference(clock.now());
    return Countdown(remaining.isNegative ? Duration.zero : remaining);
  }

  /// The time left until [until], every second; it ends once it is over.
  /// Cancelling the subscription stops the clock.
  Stream<Countdown> call(DateTime until) {
    Timer? timer;
    late final StreamController<Countdown> controller;
    void tick() {
      final countdown = at(until);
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
