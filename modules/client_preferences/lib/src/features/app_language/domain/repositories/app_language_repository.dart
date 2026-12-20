import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// Reads and stores the interface language the user chose.
abstract interface class AppLanguageRepository {
  /// Saves the interface language; null is "system default".
  FutureEither<void> setLanguage(UserLanguage? language);
  FutureEither<UserLanguage?> getLanguage();
}
