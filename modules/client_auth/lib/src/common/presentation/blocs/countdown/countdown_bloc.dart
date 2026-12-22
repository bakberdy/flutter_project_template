import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/countdown.dart';
import 'package:client_auth/src/common/domain/usecases/watch_countdown_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'countdown_bloc.freezed.dart';
part 'countdown_event.dart';
part 'countdown_state.dart';

/// A countdown to one moment for the widget that creates it, and the button
/// that waits for it.
@injectable
class CountdownBloc extends Bloc<CountdownEvent, CountdownState> {
  CountdownBloc(this._watch, @factoryParam DateTime until)
    : super(_stateOf(Countdown.until(until, now: clock.now()))) {
    on<CountdownStarted>(
      (event, emit) => emit.forEach(
        _watch.connect(until),
        onData: (result) => result.fold((_) => state, _stateOf),
      ),
      transformer: restartable(),
    );
  }

  final WatchCountdownUseCase _watch;

  @override
  Future<void> close() async {
    await _watch.disconnect();
    return super.close();
  }

  static CountdownState _stateOf(Countdown countdown) => CountdownState(
    countdown: countdown,
    actionButton: ButtonStatus.fromEnabled(enabled: countdown.isOver),
  );
}
