import 'package:core/core.dart';

/// `IDENTITY_ALREADY_REGISTERED`: the verified identity has an account
/// already.
final class IdentityAlreadyRegisteredFailure extends Failure {
  const IdentityAlreadyRegisteredFailure({
    required super.source,
    super.details,
  });
}
