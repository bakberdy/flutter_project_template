import 'package:injectable/injectable.dart';
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart';
import 'package:shared/src/features/current_user/domain/usecases/refresh_current_user_use_case.dart';

/// Forgets the signed-in user after a sign-out: a load still running is
/// dropped and the repository keeps a known guest.
@lazySingleton
class ClearCurrentUserUseCase {
  ClearCurrentUserUseCase(this._refresh, this._users);

  final RefreshCurrentUserUseCase _refresh;
  final UserRepository _users;

  void call() {
    _refresh.cancel();
    _users.hold(_users.state.signedOut());
  }
}
