import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The theme the app shows: the user's choice, or the system one when the
/// user chose "system" or nothing yet, light when that is unknown too.
@LazySingleton()
class ResolveAppliedThemeUseCase {
  const ResolveAppliedThemeUseCase();

  UserTheme call({
    required UserTheme? themeMode,
    required UserTheme? systemThemeMode,
  }) => switch (themeMode) {
    UserTheme.system || null => systemThemeMode ?? UserTheme.light,
    UserTheme.light || UserTheme.dark => themeMode,
  };
}
