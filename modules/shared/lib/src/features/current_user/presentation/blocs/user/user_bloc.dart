import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:shared/src/features/current_user/domain/usecases/load_current_user_use_case.dart';
import 'package:shared/src/features/current_user/domain/usecases/read_account_restriction_use_case.dart';

part 'user_bloc.freezed.dart';
part 'user_event.dart';

/// The signed-in user for the whole app. `SessionScope` creates it once, with
/// the user saved on the device as its first state, provides it above the app
/// and closes it; every screen reads it from the context and the route guard
/// through closures. It is never a singleton.
@injectable
class UserBloc extends Bloc<UserEvent, CurrentUserState> {
  UserBloc(
    this._load,
    this._readRestriction,
    @factoryParam User? savedUser,
  ) : super(CurrentUserState(user: savedUser)) {
    on<UserSessionEvent>(_onSessionEvent, transformer: restartable());
    on<UserRestrictionEvent>(_onRestrictionEvent, transformer: sequential());
  }

  final LoadCurrentUserUseCase _load;
  final ReadAccountRestrictionUseCase _readRestriction;

  Future<void> _onSessionEvent(
    UserSessionEvent event,
    Emitter<CurrentUserState> emit,
  ) async {
    if (event is UserSignedOut) return emit(state.signedOut());
    emit(state.loading());
    await emit.forEach(
      _load.connect(const NoParams()),
      onData: (result) => result.fold(state.failed, state.loaded),
    );
  }

  Future<void> _onRestrictionEvent(
    UserRestrictionEvent event,
    Emitter<CurrentUserState> emit,
  ) async {
    switch (event) {
      case UserAccountStateReported(:final report):
        final result = await _readRestriction(report);
        result.fold(
          (_) {},
          (restriction) => emit(state.copyWith(restriction: restriction)),
        );
      case UserRestrictionEnded():
        emit(state.copyWith(restriction: null));
    }
  }
}
