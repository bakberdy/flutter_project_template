import 'package:core/core.dart';
import 'package:shared/shared.dart';

abstract class UserPreferencesRepository {
  FutureEither<void> setTheme(UserTheme theme);
  FutureEither<UserTheme?> getTheme();

  /// Saves the interface language; null is "system default" (BRQ-02 R11).
  FutureEither<void> setLanguage(UserLanguage? language);
  FutureEither<UserLanguage?> getLanguage();
}
