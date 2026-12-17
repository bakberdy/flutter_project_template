import 'package:core/core.dart';

/// This build has no push service: the FCM adapter needs the Firebase apps
/// and the APNs key (config-todos M6), and none is configured. Silent: the
/// app shows nothing about push instead of an error.
final class PushUnavailableFailure extends Failure {
  const PushUnavailableFailure({required super.source})
    : super(
        details: const FailureDetails(statusCode: 0, type: FailureType.silent),
      );
}
