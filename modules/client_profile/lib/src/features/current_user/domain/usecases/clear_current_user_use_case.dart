import 'package:client_profile/src/features/current_user/domain/contracts/current_user_holder.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/refresh_current_user_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Forgets the signed-in user after a sign-out: a load still running is
/// dropped and the holder keeps a known guest.
@lazySingleton
class ClearCurrentUserUseCase {
  ClearCurrentUserUseCase(this._refresh, this._holder);

  final RefreshCurrentUserUseCase _refresh;
  final CurrentUserHolder _holder;

  void call() {
    _refresh.cancel();
    _holder.hold(const CurrentUserState(status: StateStatus.success()));
  }
}
