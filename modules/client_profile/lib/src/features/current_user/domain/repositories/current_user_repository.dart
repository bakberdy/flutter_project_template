import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';

/// Keeps the signed-in user in memory, so that every screen and the route
/// guard read the same one. The current-user use cases update it. It does no
/// I/O and cannot fail, so it keeps plain return types; the implementation
/// ends [changes] when the container disposes it.
abstract interface class CurrentUserRepository {
  /// The held state.
  CurrentUserState get state;

  /// Every later change of [state]; an equal state is not emitted again. The
  /// stream ends when the repository is disposed.
  Stream<CurrentUserState> get changes;

  /// Whether the repository is disposed and takes no more changes.
  bool get isClosed;

  /// Replaces the held state with [state].
  void hold(CurrentUserState state);

  /// Ends [changes]; later states are ignored.
  void dispose();
}
