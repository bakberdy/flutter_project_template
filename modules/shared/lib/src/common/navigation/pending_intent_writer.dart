import 'package:shared/src/common/navigation/pending_intent.dart';

/// Writes a guest's [PendingIntent] before the sign-in flow runs.
///
/// A pending intent cannot travel in a path, so it is written through this
/// interface before the sign-in path is opened, and read again from the
/// pending-intent store once the user is signed in (BRQ-01 S2, R4, AC4). The
/// client app provides the implementation.
abstract interface class PendingIntentWriter {
  /// Stores [intent], replacing an older one. A failure is reported by the
  /// implementation and never blocks the sign-in flow.
  Future<void> write(PendingIntent intent);
}
