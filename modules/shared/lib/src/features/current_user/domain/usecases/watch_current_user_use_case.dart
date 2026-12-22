import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart';

/// The signed-in user: [current] now, and [connect] for every later change.
@lazySingleton
class WatchCurrentUserUseCase
    implements ObservableUseCase<CurrentUserState, NoParams> {
  WatchCurrentUserUseCase(this._users);

  final UserRepository _users;

  /// The state held now, for what cannot wait: the route guard and the first
  /// state of a Bloc.
  CurrentUserState get current => _users.state;

  /// Every change after the call; an equal state is not emitted again.
  @override
  StreamEither<CurrentUserState> connect(NoParams params) =>
      _users.changes.map<Either<Failure, CurrentUserState>>(Right.new);

  // The listener's cancel releases the repository's stream.
  @override
  Future<void> disconnect() async {}
}
