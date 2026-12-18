import 'package:core/core.dart';

/// The mandatory consent C1 is not given: found before
/// sending, or `CONSENT_REQUIRED` from the backend.
final class ConsentRequiredFailure extends Failure {
  const ConsentRequiredFailure({required super.source, super.details});
}
