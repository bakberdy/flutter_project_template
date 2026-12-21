import 'package:core/core.dart';

/// The support contact the app was configured with.
abstract interface class SupportContactRepository {
  /// The configured value; null or empty when the app has none.
  FutureEither<String?> read();
}
