import 'package:core/core.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/features/current_user/domain/entities/current_user_state.dart';

/// The signed-in user: loaded from the service, cached in memory and saved on
/// the device.
///
/// The cache is what every screen and the route guard read. It is saved on
/// the device after every successful load and emptied at a log-out, when a
/// load answers that there is no session and when an account deletion is
/// requested. Its members (getters and `void` writes) do no I/O and cannot
/// fail, so they keep plain return types; the implementation ends [changes]
/// when the container disposes it.
abstract interface class UserRepository {
  /// Whether a session is stored on the device; a storage error is a
  /// failure.
  FutureEither<bool> hasSession();

  /// Loads the account of the current session and saves it on the device.
  FutureEither<User> getCurrentUser({ApiCancelToken? cancelToken});

  /// Ends the session of this device and empties the saved user. The local
  /// tokens are cleared whatever the service answers.
  FutureEither<void> logOut();

  /// Empties the user saved on the device.
  FutureEither<void> forgetSavedUser();

  /// The held state: the user read from the device at start, then every load.
  CurrentUserState get state;

  /// Every later change of [state]; an equal state is not emitted again. The
  /// stream ends when the repository is disposed.
  Stream<CurrentUserState> get changes;

  /// Whether the repository is disposed and takes no more changes.
  bool get isClosed;

  /// Replaces the held state with [state].
  void hold(CurrentUserState state);

  /// The token of the running load; null when none runs. A load whose
  /// token is not this one was replaced or cancelled, so its answer is not
  /// to be held.
  ApiCancelToken? get loadToken;

  /// Starts a load with [token]: the one still running is cancelled.
  void startLoad(ApiCancelToken token);

  /// Ends the running load.
  void endLoad();

  /// Stops the running load: its answer is dropped.
  void cancelLoad();

  /// Ends [changes]; later states are ignored.
  void dispose();
}
