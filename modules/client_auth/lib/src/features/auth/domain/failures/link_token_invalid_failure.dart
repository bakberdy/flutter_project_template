import 'package:core/core.dart';

/// `LINK_TOKEN_INVALID`: the link confirmation expired or was used; the
/// verification starts again.
final class LinkTokenInvalidFailure extends Failure {
  const LinkTokenInvalidFailure({required super.source, super.details});
}
