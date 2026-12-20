// The theme scope: the theme follows the app setting, and the system
// brightness while the setting is "system".
import 'package:client_preferences/client_preferences.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

Future<ValueGetter<ThemeMode>> _pump(
  WidgetTester tester, {
  Brightness brightness = Brightness.light,
}) async {
  final env = await ClientFakeEnvironment.create(
    viewer: const ClientViewer.signedIn(),
  );
  addTearDown(env.dispose);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  late ThemeMode mode;
  await tester.pumpWidget(
    AppThemeScope(
      builder: (context, themeMode, child) {
        mode = themeMode;
        return const SizedBox.shrink();
      },
    ),
  );
  await settleClient(tester);
  return () => mode;
}

Future<void> _choose(WidgetTester tester, UserTheme theme) async {
  tester
      .element(find.byType(SizedBox))
      .read<ThemeBloc>()
      .add(ThemeEvent.modeChanged(theme));
  await settleClient(tester);
}

void main() {
  testWidgets('with the system setting the light system brightness applies', (
    tester,
  ) async {
    final mode = await _pump(tester);
    expect(mode(), ThemeMode.light);
  });

  testWidgets('with the system setting the dark system brightness applies', (
    tester,
  ) async {
    final mode = await _pump(tester, brightness: Brightness.dark);
    expect(mode(), ThemeMode.dark);
  });

  testWidgets('the system setting follows a change of the brightness', (
    tester,
  ) async {
    final mode = await _pump(tester);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await settleClient(tester);
    expect(mode(), ThemeMode.dark);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await settleClient(tester);
    expect(mode(), ThemeMode.light);
  });

  testWidgets('the app setting applies at once and wins over the system', (
    tester,
  ) async {
    final mode = await _pump(tester);
    await _choose(tester, UserTheme.dark);
    expect(mode(), ThemeMode.dark);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await settleClient(tester);
    expect(mode(), ThemeMode.dark);

    await _choose(tester, UserTheme.light);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await settleClient(tester);
    expect(mode(), ThemeMode.light);
  });

  testWidgets('going back to the system setting follows the brightness', (
    tester,
  ) async {
    final mode = await _pump(tester, brightness: Brightness.dark);
    await _choose(tester, UserTheme.light);
    expect(mode(), ThemeMode.light);
    await _choose(tester, UserTheme.system);
    expect(mode(), ThemeMode.dark);
  });
}
