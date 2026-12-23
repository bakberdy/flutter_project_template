import 'package:core/core.dart';

/// What the session keeps on the device.
abstract interface class SessionRepository {
  /// Removes the tokens of this device. The session is already ended on the
  /// server.
  FutureEither<void> clearTokens();
}
