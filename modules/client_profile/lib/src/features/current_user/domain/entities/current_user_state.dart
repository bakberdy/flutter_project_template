import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/shared.dart';

part 'current_user_state.freezed.dart';

/// The signed-in user as the app knows it, and where its last load stands.
///
/// [status] is initial until the first load, loading while one runs, success
/// once it is known (a null [user] is a guest) and error when the last load
/// failed; [user] then keeps the last known value.
@freezed
sealed class CurrentUserState with _$CurrentUserState {
  const factory CurrentUserState({
    User? user,
    @Default(StateStatus.initial()) StateStatus status,
  }) = _CurrentUserState;

  const CurrentUserState._();

  /// Whether a load has ended: the state is neither initial nor loading.
  bool get isSettled => !status.isLoading && !status.isInitial;
}
