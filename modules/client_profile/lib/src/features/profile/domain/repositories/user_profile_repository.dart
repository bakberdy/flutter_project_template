import 'package:core/core.dart';
import 'package:shared/shared.dart';

abstract class UserProfileRepository {
  /// Whether a session is stored on the device; a storage error is a
  /// failure.
  FutureEither<bool> hasSession();

  FutureEither<User> getCurrentUser({ApiCancelToken? cancelToken});

  FutureEither<void> logOut();
}
