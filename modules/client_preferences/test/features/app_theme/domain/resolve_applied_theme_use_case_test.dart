import 'package:client_preferences/src/features/app_theme/domain/usecases/resolve_applied_theme_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  Future<UserTheme?> resolve({
    required UserTheme? themeMode,
    required UserTheme? systemThemeMode,
  }) async {
    final result = await const ResolveAppliedThemeUseCase()(
      ResolveAppliedThemeParams(
        themeMode: themeMode,
        systemThemeMode: systemThemeMode,
      ),
    );
    return result.toOption().toNullable();
  }

  test('a chosen light or dark theme wins over the system', () async {
    expect(
      await resolve(
        themeMode: UserTheme.dark,
        systemThemeMode: UserTheme.light,
      ),
      UserTheme.dark,
    );
    expect(
      await resolve(
        themeMode: UserTheme.light,
        systemThemeMode: UserTheme.dark,
      ),
      UserTheme.light,
    );
  });

  test('"system" and no choice follow the system theme', () async {
    expect(
      await resolve(
        themeMode: UserTheme.system,
        systemThemeMode: UserTheme.dark,
      ),
      UserTheme.dark,
    );
    expect(
      await resolve(themeMode: null, systemThemeMode: UserTheme.dark),
      UserTheme.dark,
    );
  });

  test('an unknown system theme falls back to light', () async {
    expect(
      await resolve(themeMode: UserTheme.system, systemThemeMode: null),
      UserTheme.light,
    );
  });
}
