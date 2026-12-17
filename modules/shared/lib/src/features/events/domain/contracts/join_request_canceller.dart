import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Cancels the signed-in user's pending join request of an event (BRQ-05 S2
/// step 3, R15, AC15), for modules that do not own participation (the request
/// detail of My requests). The events module implements it.
abstract interface class JoinRequestCanceller {
  /// Cancels the pending request of [eventId]; a request that is no longer
  /// pending comes back as the server's error code.
  FutureEither<Unit> cancel(String eventId);
}
