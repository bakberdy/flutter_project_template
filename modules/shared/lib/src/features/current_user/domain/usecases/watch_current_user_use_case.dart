import 'package:injectable/injectable.dart';
import 'package:shared/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart';

/// The signed-in user: [current] now, and [call] for every later change.
@lazySingleton
class WatchCurrentUserUseCase {
  WatchCurrentUserUseCase(this._users);

  final UserRepository _users;

  /// The state held now.
  CurrentUserState get current => _users.state;

  /// Every change after the call; an equal state is not emitted again.
  Stream<CurrentUserState> call() => _users.changes;
}
