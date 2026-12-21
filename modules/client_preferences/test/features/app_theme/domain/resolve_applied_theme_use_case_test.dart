import 'package:client_preferences/src/features/app_theme/domain/usecases/resolve_applied_theme_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  const resolve = ResolveAppliedThemeUseCase();

  test('a chosen light or dark theme wins over the system', () {
    expect(
      resolve(themeMode: UserTheme.dark, systemThemeMode: UserTheme.light),
      UserTheme.dark,
    );
    expect(
      resolve(themeMode: UserTheme.light, systemThemeMode: UserTheme.dark),
      UserTheme.light,
    );
  });

  test('"system" and no choice follow the system theme', () {
    expect(
      resolve(themeMode: UserTheme.system, systemThemeMode: UserTheme.dark),
      UserTheme.dark,
    );
    expect(
      resolve(themeMode: null, systemThemeMode: UserTheme.dark),
      UserTheme.dark,
    );
  });

  test('an unknown system theme falls back to light', () {
    expect(
      resolve(themeMode: UserTheme.system, systemThemeMode: null),
      UserTheme.light,
    );
  });
}
