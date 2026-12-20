import 'dart:async';

import 'package:client_auth/src/common/domain/usecases/watch_countdown_use_case.dart';
import 'package:client_auth/src/common/presentation/blocs/countdown/countdown_bloc.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const watch = WatchCountdownUseCase();

  testWidgets('the Bloc enables its button once the countdown is over', (
    tester,
  ) async {
    final bloc = CountdownBloc(
      watch,
      clock.now().add(const Duration(seconds: 1)),
    )..add(const CountdownEvent.started());
    expect(bloc.state.actionButton, ButtonStatus.disabled);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(bloc.state.actionButton, ButtonStatus.enabled);
    expect(bloc.state.countdown.isOver, isTrue);
    unawaited(bloc.close());
    await tester.pump();
  });

  testWidgets('closing the Bloc stops the clock', (tester) async {
    final bloc = CountdownBloc(
      watch,
      clock.now().add(const Duration(minutes: 1)),
    )..add(const CountdownEvent.started());
    await tester.pump();
    unawaited(bloc.close());
    await tester.pump();
    // No timer is left pending: the test would fail otherwise.
  });
}
