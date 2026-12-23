import 'package:core/core.dart';
import 'package:shared/src/common/domain/entities/user.dart';

/// The signed-in user: loaded from the service and saved on the device.
abstract interface class UserRepository {
  /// Whether a session is stored on the device; a storage error is a
  /// failure.
  FutureEither<bool> hasSession();

  /// The user saved on the device by the last load; null when there is none.
  FutureEither<User?> savedUser();

  /// Loads the account of the current session and saves it on the device. The
  /// answer does not wait for the save.
  FutureEither<User> getCurrentUser({ApiCancelToken? cancelToken});

  /// Ends the session of this device and empties the saved user, whatever the
  /// service answers. A token the device refuses to delete is a failure, and
  /// counts as deleted all the same.
  FutureEither<void> logOut();

  /// Empties the user saved on the device.
  FutureEither<void> forgetSavedUser();
}
