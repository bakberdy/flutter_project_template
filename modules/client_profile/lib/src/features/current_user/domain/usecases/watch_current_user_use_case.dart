import 'package:client_profile/src/features/current_user/domain/contracts/current_user_holder.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:injectable/injectable.dart';

/// The signed-in user: [current] now, and [call] for every later change.
@lazySingleton
class WatchCurrentUserUseCase {
  WatchCurrentUserUseCase(this._holder);

  final CurrentUserHolder _holder;

  /// The state held now.
  CurrentUserState get current => _holder.state;

  /// Every change after the call; an equal state is not emitted again.
  Stream<CurrentUserState> call() => _holder.changes;
}
