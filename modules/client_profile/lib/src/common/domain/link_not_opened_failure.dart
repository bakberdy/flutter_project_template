import 'package:core/core.dart';

/// The system could not open a link: the browser, the mail app or the phone
/// app did not take it.
final class LinkNotOpenedFailure extends Failure {
  const LinkNotOpenedFailure({required super.source, super.details});
}
