import 'package:core/core.dart';

/// `LINK_TOKEN_INVALID`: the link confirmation expired or was used; the
/// verification starts again (BRQ-01 A12, Story 101.4 D6).
final class LinkTokenInvalidFailure extends Failure {
  const LinkTokenInvalidFailure({required super.source, super.details});
}
