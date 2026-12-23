import 'package:core/core.dart';

/// A link was not opened: the app has none it may open, or the browser, the
/// mail app or the phone app did not take it.
final class LinkNotOpenedFailure extends Failure {
  const LinkNotOpenedFailure({required super.source, super.details});
}
