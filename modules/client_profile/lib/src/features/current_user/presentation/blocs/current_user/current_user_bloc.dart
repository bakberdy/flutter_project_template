import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/refresh_current_user_use_case.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/watch_current_user_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'current_user_bloc.freezed.dart';
part 'current_user_event.dart';

/// The signed-in user for the widget that creates it: it follows the
/// [CurrentUserState] the current-user use cases keep. Each widget creates
/// its own; the user itself is held once, in the domain.
@injectable
class CurrentUserBloc extends Bloc<CurrentUserEvent, CurrentUserState> {
  CurrentUserBloc(this._watch, this._refresh) : super(_watch.current) {
    on<CurrentUserStarted>(_onStarted, transformer: restartable());
    on<CurrentUserRefreshRequested>(
      _onRefreshRequested,
      transformer: droppable(),
    );
  }

  final WatchCurrentUserUseCase _watch;
  final RefreshCurrentUserUseCase _refresh;

  Future<void> _onStarted(
    CurrentUserStarted event,
    Emitter<CurrentUserState> emit,
  ) async {
    emit(_watch.current);
    await emit.forEach(_watch(), onData: (state) => state);
  }

  Future<void> _onRefreshRequested(
    CurrentUserRefreshRequested event,
    Emitter<CurrentUserState> emit,
  ) => _refresh();
}
