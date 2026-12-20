import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';

/// Keeps the signed-in user in memory, so that every screen, gate and
/// coordinator reads the same one. The current-user use cases update it.
abstract interface class CurrentUserHolder {
  /// The held state.
  CurrentUserState get state;

  /// Every later change of [state]; an equal state is not emitted again. The
  /// stream ends when the holder is disposed.
  Stream<CurrentUserState> get changes;

  /// Whether the holder is disposed and takes no more changes.
  bool get isClosed;

  /// Replaces the held state with [state].
  void hold(CurrentUserState state);

  /// Ends [changes]; later states are ignored.
  Future<void> dispose();
}
