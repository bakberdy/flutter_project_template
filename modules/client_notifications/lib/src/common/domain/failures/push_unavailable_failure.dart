import 'package:core/core.dart';

/// This build has no push provider: none is connected (see `docs/push.md` of
/// the module). Silent: the app shows nothing about push instead of an error.
final class PushUnavailableFailure extends Failure {
  const PushUnavailableFailure({required super.source})
    : super(
        details: const FailureDetails(statusCode: 0, type: FailureType.silent),
      );
}
