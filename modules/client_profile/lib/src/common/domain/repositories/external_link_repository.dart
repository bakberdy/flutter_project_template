import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Opens a link outside the app: the system browser, the mail app or the
/// phone app.
abstract interface class ExternalLinkRepository {
  /// Opens [uri]; which links may be opened is up to the use case. Fails with
  /// `LinkNotOpenedFailure` when it could not be opened.
  FutureEither<Unit> open(Uri uri);
}
