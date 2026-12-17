import 'package:core/core.dart';

/// `REQUEST_NOT_FOUND`: the request no longer exists; the client opens the
/// list (BRQ-02 S8).
final class RequestNotFoundFailure extends Failure {
  const RequestNotFoundFailure({required super.source, super.details});
}
