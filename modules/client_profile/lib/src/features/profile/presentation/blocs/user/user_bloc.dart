import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/profile/domain/usecases/get_current_user_use_case.dart';
import 'package:client_profile/src/features/profile/domain/usecases/log_out_use_case.dart';
import 'package:core/api/models/api_cancel_token.dart';
import 'package:core/bloc/state_status/state_status.dart';
import 'package:core/usecases/use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'user_bloc.freezed.dart';
part 'user_event.dart';
part 'user_state.dart';

const _requestTimeout = Duration(seconds: 10);

/// Closes the singleton when the container is reset. The close is not awaited:
/// a load that is still running ends on its own, and a container reset in the
/// middle of a widget test must not wait for it on the fake clock.
void disposeUserBloc(UserBloc bloc) => unawaited(bloc.close());

/// The one `UserBloc` of the app: a lazy singleton, so the gates, the
/// coordinators and the screens all read the same user. The container closes
/// it when it is reset; no widget owns it.
@LazySingleton(dispose: disposeUserBloc)
class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc(this.getUserUseCase, this.logOutUseCase) : super(const UserState()) {
    on<UserEvent>(_onEvent, transformer: restartable());
  }
  final GetCurrentUserUseCase getUserUseCase;
  final LogOutUseCase logOutUseCase;

  ApiCancelToken? _getCurrentUserCancelToken;

  Future<void> _onEvent(UserEvent event, Emitter<UserState> emit) async {
    switch (event) {
      case UserRefreshEvent():
        await _getCurrentUser(emit);
        return;
      case UserLoggedOutEvent():
        _getCurrentUserCancelToken?.cancel();
        _getCurrentUserCancelToken = null;
        // The use case clears the tokens whatever the request answers.
        await logOutUseCase(const NoParams());
        emit(const UserState(status: StateStatus.success()));
        return;
    }
  }

  Future<void> _getCurrentUser(Emitter<UserState> emit) async {
    _getCurrentUserCancelToken?.cancel();
    _getCurrentUserCancelToken = ApiCancelToken();

    emit(state.copyWith(status: const StateStatus.loading()));

    final result = await getUserUseCase((
      cancelToken: _getCurrentUserCancelToken,
      timeout: _requestTimeout,
    ));

    if (emit.isDone) return;

    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (user) =>
          emit(state.copyWith(user: user, status: const StateStatus.success())),
    );
  }

  @override
  Future<void> close() {
    _getCurrentUserCancelToken?.cancel();
    return super.close();
  }
}
