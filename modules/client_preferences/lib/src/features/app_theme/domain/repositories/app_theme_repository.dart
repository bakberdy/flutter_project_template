import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// Reads and stores the app theme the user chose. The theme stays on the
/// device.
abstract interface class AppThemeRepository {
  FutureEither<void> setTheme(UserTheme theme);
  FutureEither<UserTheme?> getTheme();
}
