import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/src/common/navigation/pending_intent.dart';

/// Keeps the one [PendingIntent] of the device (BRQ-01 R4, A5): saving
/// replaces the old one, and an intent older than 24 hours is gone. Every
/// operation returns a failure instead of throwing when the device storage
/// fails.
abstract interface class PendingIntentStore {
  /// Stores [intent] in place of any earlier one.
  FutureEither<Unit> save(PendingIntent intent);

  /// Returns the stored intent and removes it; null when none, expired or
  /// unreadable.
  FutureEither<PendingIntent?> take();

  /// Returns the stored intent without removing it; null when none,
  /// expired or unreadable.
  FutureEither<PendingIntent?> peek();

  /// Removes the stored intent.
  FutureEither<Unit> clear();
}
