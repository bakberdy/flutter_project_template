import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:shared/src/features/current_user/domain/usecases/refresh_current_user_use_case.dart';
import 'package:shared/src/features/current_user/domain/usecases/watch_current_user_use_case.dart';

part 'user_bloc.freezed.dart';
part 'user_event.dart';

/// The signed-in user for the whole app: it follows the [CurrentUserState]
/// the user repository holds. It is never a singleton: `SessionScope` creates
/// it once, provides it above the app and closes it, and every screen reads
/// it from the context.
@injectable
class UserBloc extends Bloc<UserEvent, CurrentUserState> {
  UserBloc(this._watch, this._refresh) : super(_watch.current) {
    on<UserStarted>(_onStarted, transformer: restartable());
    on<UserRefreshRequested>(_onRefreshRequested, transformer: droppable());
  }

  final WatchCurrentUserUseCase _watch;
  final RefreshCurrentUserUseCase _refresh;

  Future<void> _onStarted(
    UserStarted event,
    Emitter<CurrentUserState> emit,
  ) async {
    emit(_watch.current);
    await emit.forEach(
      _watch.connect(const NoParams()),
      onData: (change) => change.getOrElse(() => state),
    );
  }

  Future<void> _onRefreshRequested(
    UserRefreshRequested event,
    Emitter<CurrentUserState> emit,
  ) => _refresh(CurrentUserRefresh.load);
}
